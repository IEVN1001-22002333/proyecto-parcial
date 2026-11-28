from flask import Blueprint, request, jsonify
from app.db import fetch_all, fetch_one, execute
from app.utils.auth import admin_required
from app.utils.crud import combinar, actualizar, formatear, obligatorio_faltante
from app.utils.codigos import asignar_sku

materias_bp = Blueprint("materias", __name__)

CONSULTA = """
SELECT mp.id, mp.sku, mp.nombre, mp.unidad, mp.largo_cm, mp.ancho_cm, mp.existencia, mp.stock_minimo, mp.proveedor_id,
       pv.nombre AS proveedor, mp.activo,
       (SELECT COUNT(*) FROM restos r WHERE r.materia_id = mp.id AND r.estado = 'disponible') AS restos,
       EXISTS(SELECT 1 FROM producto_materiales pm WHERE pm.materia_id = mp.id AND pm.largo_cm IS NOT NULL) AS en_receta,
       CASE WHEN mp.existencia < mp.stock_minimo THEN 'bajo' ELSE 'disponible' END AS estado
FROM materias_primas mp
LEFT JOIN proveedores pv ON pv.id = mp.proveedor_id
"""
CAMPOS_EDITABLES = ["nombre", "unidad", "largo_cm", "ancho_cm", "stock_minimo", "proveedor_id", "activo"]


def agregar_medida(materia):
    materia["en_receta"] = bool(materia.get("en_receta"))
    if materia["largo_cm"] is None:
        materia["medida_estandar"] = None
    elif materia["ancho_cm"] is None:
        materia["medida_estandar"] = f"{float(materia['largo_cm']):g} cm"
    else:
        materia["medida_estandar"] = f"{float(materia['largo_cm']):g} × {float(materia['ancho_cm']):g} cm"
    return materia


def validar_medidas(largo, ancho):
    if largo in (None, "") and ancho in (None, ""):
        return None, None, None
    if largo in (None, ""):
        return None, None, "Para usar medida estándar escribe al menos el largo"
    try:
        largo = float(largo)
        ancho = None if ancho in (None, "") else float(ancho)
    except (TypeError, ValueError):
        return None, None, "Largo y ancho estándar deben ser números"
    if largo <= 0 or (ancho is not None and ancho <= 0):
        return None, None, "Largo y ancho estándar deben ser mayores a 0"
    return largo, ancho, None


def medida_distinta(actual, nueva):
    if actual is None or nueva is None:
        return (actual is None) != (nueva is None)
    return abs(float(actual) - float(nueva)) > 0.001


@materias_bp.route("/materias-primas", methods=["GET"])
@admin_required
def listar_materias():
    materias = fetch_all(CONSULTA + " ORDER BY mp.nombre")
    return jsonify([formatear(agregar_medida(m)) for m in materias])


@materias_bp.route("/materias-primas/reposicion", methods=["GET"])
@admin_required
def reposicion():
    materias = fetch_all(CONSULTA + """
WHERE mp.existencia < mp.stock_minimo
ORDER BY (mp.stock_minimo - mp.existencia) DESC
""")
    resultado = []
    for materia in materias:
        materia["faltante"] = materia["stock_minimo"] - materia["existencia"]
        resultado.append(formatear(agregar_medida(materia)))
    return jsonify(resultado)


@materias_bp.route("/materias-primas/movimientos", methods=["GET"])
@admin_required
def movimientos():
    movimientos = fetch_all("""
SELECT m.id, mp.nombre AS materia, m.tipo, m.cantidad, m.motivo, m.fecha
FROM movimientos_materia_prima m
JOIN materias_primas mp ON mp.id = m.materia_id
ORDER BY m.id DESC
""")
    return jsonify(movimientos)


@materias_bp.route("/materias-primas/<int:materia_id>", methods=["GET"])
@admin_required
def obtener_materia(materia_id):
    materia = fetch_one(CONSULTA + " WHERE mp.id = %s", (materia_id,))
    if not materia:
        return jsonify({"error": "Materia prima no encontrada"}), 404
    return jsonify(formatear(agregar_medida(materia)))


@materias_bp.route("/materias-primas", methods=["POST"])
@admin_required
def crear_materia():
    data = request.get_json() or {}
    nombre = (data.get("nombre") or "").strip()
    unidad = (data.get("unidad") or "").strip()
    if not nombre or not unidad:
        return jsonify({"error": "Nombre y unidad son obligatorios"}), 400

    largo, ancho, error = validar_medidas(data.get("largo_cm"), data.get("ancho_cm"))
    if error:
        return jsonify({"error": error}), 400

    nuevo_id = execute(
        """INSERT INTO materias_primas (nombre, unidad, largo_cm, ancho_cm, existencia, stock_minimo, proveedor_id)
           VALUES (%s, %s, %s, %s, 0, %s, %s)""",
        (nombre, unidad, largo, ancho, float(data.get("stock_minimo") or 0), data.get("proveedor_id") or None),
    )
    sku = asignar_sku("materias_primas", nuevo_id)
    return jsonify({"id": nuevo_id, "sku": sku}), 201


@materias_bp.route("/materias-primas/<int:materia_id>", methods=["PUT"])
@admin_required
def actualizar_materia(materia_id):
    materia = fetch_one("SELECT * FROM materias_primas WHERE id = %s", (materia_id,))
    if not materia:
        return jsonify({"error": "Materia prima no encontrada"}), 404
    valores = combinar(materia, request.get_json() or {}, CAMPOS_EDITABLES)
    falta = obligatorio_faltante(valores, {"nombre": "El nombre", "unidad": "La unidad"})
    if falta:
        return jsonify({"error": falta}), 400
    valores["stock_minimo"] = valores["stock_minimo"] or 0
    largo, ancho, error = validar_medidas(valores["largo_cm"], valores["ancho_cm"])
    if error:
        return jsonify({"error": error}), 400
    valores["largo_cm"] = largo
    valores["ancho_cm"] = ancho
    usada = fetch_one(
        "SELECT 1 FROM producto_materiales WHERE materia_id = %s AND largo_cm IS NOT NULL LIMIT 1",
        (materia_id,),
    )
    if usada and (medida_distinta(materia["largo_cm"], largo) or medida_distinta(materia["ancho_cm"], ancho)):
        return jsonify({
            "error": f"Las medidas de {materia['nombre']} ya se usan en recetas de productos y no se pueden modificar. "
                     "Crea otra materia prima con la medida nueva."
        }), 409

    actualizar("materias_primas", materia_id, valores)
    return jsonify({"mensaje": "Materia prima actualizada"})


@materias_bp.route("/materias-primas/<int:materia_id>", methods=["DELETE"])
@admin_required
def eliminar_materia(materia_id):
    if not fetch_one("SELECT id FROM materias_primas WHERE id = %s", (materia_id,)):
        return jsonify({"error": "Materia prima no encontrada"}), 404
    usada = (
        fetch_one("SELECT 1 FROM producto_materiales WHERE materia_id = %s LIMIT 1", (materia_id,))
        or fetch_one("SELECT 1 FROM compras WHERE materia_id = %s LIMIT 1", (materia_id,))
        or fetch_one("SELECT 1 FROM ordenes_materiales WHERE materia_id = %s LIMIT 1", (materia_id,))
    )
    if usada:
        return jsonify({"error": "La materia prima está en uso y no se puede eliminar"}), 409
    execute("DELETE FROM materias_primas WHERE id = %s", (materia_id,))
    return jsonify({"mensaje": "Materia prima eliminada"})
