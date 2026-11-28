from datetime import date
from flask import Blueprint, request, jsonify
from app.db import fetch_all, fetch_one, execute
from app.utils.auth import admin_required
from app.utils.crud import combinar, actualizar, formatear, obligatorio_faltante
from app.services.entregas_service import indicadores_entregas
from app.services.estado_pedido_service import faltante_de_pedido, saldo_de_pedido, sincronizar_estado_pedido

entregas_bp = Blueprint("entregas", __name__)

ESTADOS = ("pendiente", "en_ruta", "entregado")
CONSULTA = """
SELECT e.id, e.pedido_id, p.folio, c.nombre AS cliente, e.estado, e.fecha_envio, e.fecha_entrega,
       DATEDIFF(e.fecha_entrega, e.fecha_envio) AS dias_entrega, e.calificacion, e.dano_traslado,
       e.paqueteria, e.numero_guia, e.direccion
FROM entregas e
JOIN pedidos p ON p.id = e.pedido_id
JOIN clientes c ON c.id = p.cliente_id
"""
CAMPOS_EDITABLES = ["direccion", "paqueteria", "numero_guia", "fecha_envio", "fecha_entrega",
                    "estado", "calificacion", "dano_traslado"]
MENSAJE_FALTANTE = "Aún faltan piezas por fabricar para este pedido"
MENSAJE_SALDO = "El pedido aún tiene saldo pendiente de cobro"


@entregas_bp.route("/entregas", methods=["GET"])
@admin_required
def listar_entregas():
    entregas = fetch_all(CONSULTA + " ORDER BY e.id DESC")
    return jsonify([formatear(e) for e in entregas])


@entregas_bp.route("/entregas/indicadores", methods=["GET"])
@admin_required
def indicadores():
    return jsonify(indicadores_entregas())


@entregas_bp.route("/entregas", methods=["POST"])
@admin_required
def crear_entrega():
    data = request.get_json() or {}
    pedido_id = data.get("pedido_id")
    if not pedido_id:
        return jsonify({"error": "Pedido y dirección son obligatorios"}), 400
    pedido = fetch_one("SELECT id, direccion_entrega FROM pedidos WHERE id = %s", (pedido_id,))
    if not pedido:
        return jsonify({"error": "Pedido no encontrado"}), 404
    direccion = (data.get("direccion") or pedido["direccion_entrega"] or "").strip()
    if not direccion:
        return jsonify({"error": "Pedido y dirección son obligatorios"}), 400
    if fetch_one("SELECT id FROM entregas WHERE pedido_id = %s", (pedido_id,)):
        return jsonify({"error": "El pedido ya tiene entrega"}), 409
    if faltante_de_pedido(pedido_id) > 0:
        return jsonify({"error": MENSAJE_FALTANTE}), 409

    fecha_envio = data.get("fecha_envio") or None
    if fecha_envio and saldo_de_pedido(pedido_id) > 0:
        return jsonify({"error": MENSAJE_SALDO}), 409
    estado = "en_ruta" if fecha_envio else "pendiente"
    entrega_id = execute(
        """INSERT INTO entregas (pedido_id, direccion, paqueteria, numero_guia, fecha_envio, estado)
           VALUES (%s, %s, %s, %s, %s, %s)""",
        (pedido_id, direccion, data.get("paqueteria"), data.get("numero_guia"), fecha_envio, estado),
    )
    if estado == "en_ruta":
        execute("UPDATE pedidos SET estado = 'enviado' WHERE id = %s", (pedido_id,))
    return jsonify({"id": entrega_id}), 201


@entregas_bp.route("/entregas/<int:entrega_id>", methods=["PUT"])
@admin_required
def actualizar_entrega(entrega_id):
    entrega = fetch_one("SELECT * FROM entregas WHERE id = %s", (entrega_id,))
    if not entrega:
        return jsonify({"error": "Entrega no encontrada"}), 404

    valores = combinar(entrega, request.get_json() or {}, CAMPOS_EDITABLES)
    falta = obligatorio_faltante(valores, {"direccion": "La dirección"})
    if falta:
        return jsonify({"error": falta}), 400
    anterior = entrega["estado"]
    nuevo = valores["estado"]
    pedido_id = entrega["pedido_id"]

    if nuevo not in ESTADOS:
        return jsonify({"error": "Estado inválido"}), 400
    if anterior == "entregado" and nuevo != "entregado":
        return jsonify({"error": "Una entrega entregada no puede regresar"}), 409
    if nuevo != anterior and nuevo != "pendiente" and faltante_de_pedido(pedido_id) > 0:
        return jsonify({"error": MENSAJE_FALTANTE}), 409
    if nuevo != anterior and nuevo != "pendiente" and saldo_de_pedido(pedido_id) > 0:
        return jsonify({"error": MENSAJE_SALDO}), 409

    if valores["calificacion"] is not None:
        try:
            valores["calificacion"] = int(valores["calificacion"])
        except (TypeError, ValueError):
            return jsonify({"error": "La calificación debe ser un número del 1 al 5"}), 400
        if not 1 <= valores["calificacion"] <= 5:
            return jsonify({"error": "La calificación debe estar entre 1 y 5"}), 400
        if nuevo != "entregado":
            return jsonify({"error": "Solo se puede calificar una entrega ya entregada"}), 409

    if nuevo == "en_ruta" and anterior != "en_ruta":
        valores["fecha_envio"] = valores["fecha_envio"] or date.today()
        execute("UPDATE pedidos SET estado = 'enviado' WHERE id = %s", (pedido_id,))
    elif nuevo == "entregado" and anterior != "entregado":
        valores["fecha_envio"] = valores["fecha_envio"] or date.today()
        valores["fecha_entrega"] = valores["fecha_entrega"] or date.today()
        execute("UPDATE pedidos SET estado = 'entregado' WHERE id = %s", (pedido_id,))
    elif nuevo == "pendiente" and anterior != "pendiente":
        execute("UPDATE pedidos SET estado = 'pendiente' WHERE id = %s", (pedido_id,))

    actualizar("entregas", entrega_id, valores)
    if nuevo == "pendiente":
        sincronizar_estado_pedido(pedido_id)
    return jsonify({"mensaje": "Entrega actualizada"})
