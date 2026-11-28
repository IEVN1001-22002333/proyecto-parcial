from flask import Blueprint, request, jsonify
from app.db import fetch_all, fetch_one, execute
from app.utils.auth import admin_required
from app.services.restos_service import es_util, piezas_de_materia, guardar_merma, numero, recuperar_mermas

restos_bp = Blueprint("restos", __name__)


def medida_texto(largo, ancho):
    if ancho is None:
        return f"{float(largo):g} cm"
    return f"{float(largo):g} × {float(ancho):g} cm"


def descartar_resto(resto, motivo, recuperable=True):
    execute("UPDATE restos SET estado = 'descartado' WHERE id = %s", (resto["id"],))
    guardar_merma(resto["materia_id"], resto["largo_cm"], resto["ancho_cm"], motivo, recuperable=recuperable)


@restos_bp.route("/restos", methods=["GET"])
@admin_required
def listar_restos():
    filas = fetch_all(
        """SELECT r.id, r.materia_id, mp.nombre AS materia, r.largo_cm, r.ancho_cm, r.origen, r.creado_en
           FROM restos r JOIN materias_primas mp ON mp.id = r.materia_id
           WHERE r.estado = 'disponible'
           ORDER BY mp.nombre, r.largo_cm * COALESCE(r.ancho_cm, 1) DESC"""
    )
    piezas = {}
    for fila in filas:
        if fila["materia_id"] not in piezas:
            piezas[fila["materia_id"]] = piezas_de_materia(fila["materia_id"])
        hueco = (float(fila["largo_cm"]), numero(fila["ancho_cm"]))
        fila["medida"] = medida_texto(fila["largo_cm"], fila["ancho_cm"])
        fila["util"] = es_util(hueco, piezas[fila["materia_id"]])
    return jsonify(filas)


@restos_bp.route("/restos/<int:resto_id>/descartar", methods=["POST"])
@admin_required
def descartar(resto_id):
    resto = fetch_one("SELECT * FROM restos WHERE id = %s", (resto_id,))
    if not resto:
        return jsonify({"error": "Resto no encontrado"}), 404
    if resto["estado"] != "disponible":
        return jsonify({"error": "Ese resto ya no está disponible"}), 409
    descartar_resto(resto, "Descartado manualmente", recuperable=False)
    return jsonify({"mensaje": "Resto descartado y registrado como merma"})


@restos_bp.route("/restos/<int:resto_id>", methods=["DELETE"])
@admin_required
def eliminar_resto(resto_id):
    resto = fetch_one("SELECT id, estado FROM restos WHERE id = %s", (resto_id,))
    if not resto:
        return jsonify({"error": "Resto no encontrado"}), 404
    if resto["estado"] != "disponible":
        return jsonify({"error": "Ese resto ya no está disponible"}), 409
    # Sale de la lista sin registrarse como merma. La fila se conserva como
    # 'descartado' para no romper la reversa de la orden que lo generó.
    execute("UPDATE restos SET estado = 'descartado' WHERE id = %s", (resto_id,))
    return jsonify({"mensaje": "Resto eliminado"})


@restos_bp.route("/restos/descartar-inutiles", methods=["POST"])
@admin_required
def descartar_inutiles():
    restos = fetch_all("SELECT * FROM restos WHERE estado = 'disponible'")
    piezas = {}
    descartados = 0
    for resto in restos:
        if resto["materia_id"] not in piezas:
            piezas[resto["materia_id"]] = piezas_de_materia(resto["materia_id"])
        hueco = (float(resto["largo_cm"]), numero(resto["ancho_cm"]))
        if not es_util(hueco, piezas[resto["materia_id"]]):
            descartar_resto(resto, "Descartado por no caber en ninguna receta")
            descartados += 1
    return jsonify({"descartados": descartados})


@restos_bp.route("/mermas", methods=["GET"])
@admin_required
def listar_mermas():
    filas = fetch_all(
        """SELECT m.id, m.materia_id, mp.nombre AS materia, m.largo_cm, m.ancho_cm, m.motivo, m.recuperable, m.fecha
           FROM mermas m JOIN materias_primas mp ON mp.id = m.materia_id
           ORDER BY m.id DESC"""
    )
    piezas = {}
    for fila in filas:
        if fila["materia_id"] not in piezas:
            piezas[fila["materia_id"]] = piezas_de_materia(fila["materia_id"])
        hueco = (float(fila["largo_cm"]), numero(fila["ancho_cm"]))
        fila["medida"] = medida_texto(fila["largo_cm"], fila["ancho_cm"])
        fila["recuperable"] = bool(fila["recuperable"])
        # Cabe en alguna pieza de las recetas de hoy, así que se puede regresar a restos
        fila["util"] = fila["recuperable"] and bool(piezas[fila["materia_id"]]) and es_util(hueco, piezas[fila["materia_id"]])
    return jsonify(filas)


@restos_bp.route("/mermas/recuperar", methods=["POST"])
@admin_required
def recuperar():
    recuperadas = recuperar_mermas()
    return jsonify({"recuperadas": recuperadas})


@restos_bp.route("/mermas/<int:merma_id>", methods=["DELETE"])
@admin_required
def eliminar_merma(merma_id):
    if not fetch_one("SELECT id FROM mermas WHERE id = %s", (merma_id,)):
        return jsonify({"error": "Merma no encontrada"}), 404
    execute("DELETE FROM mermas WHERE id = %s", (merma_id,))
    return jsonify({"mensaje": "Merma eliminada"})
