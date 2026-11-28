from datetime import date
from flask import Blueprint, request, jsonify
from app.db import fetch_all, fetch_one, execute
from app.utils.auth import admin_required
from app.utils.crud import formatear
from app.utils.fechas import inicio_y_fin_mes
from app.services.pedidos_service import ventas_entre
from app.services.estado_pedido_service import sincronizar_estado_pedido

ventas_bp = Blueprint("ventas", __name__)

METODOS = ("tarjeta", "transferencia", "efectivo")
ESTADOS_PAGO = ("pendiente", "confirmado", "rechazado")
CONSULTA_PAGOS = """
SELECT pg.id, pg.pedido_id, p.folio, c.nombre AS cliente, pg.monto, pg.metodo, pg.estado, pg.fecha
FROM pagos pg
JOIN pedidos p ON p.id = pg.pedido_id
JOIN clientes c ON c.id = p.cliente_id
"""


@ventas_bp.route("/ventas/resumen", methods=["GET"])
@admin_required
def resumen():
    hoy = date.today()
    mes = request.args.get("mes") or f"{hoy.year}-{hoy.month:02d}"
    try:
        anio, numero = map(int, mes.split("-"))
        inicio, fin = inicio_y_fin_mes(anio, numero)
    except ValueError:
        return jsonify({"error": "El mes debe tener formato AAAA-MM"}), 400

    ventas = ventas_entre(inicio, fin)
    cobrado = float(fetch_one(
        "SELECT COALESCE(SUM(monto), 0) AS total FROM pagos WHERE estado = 'confirmado' AND fecha >= %s AND fecha < %s",
        (inicio, fin),
    )["total"])
    return jsonify({
        "mes": mes,
        "ventas": ventas,
        "cobrado": cobrado,
        "pendiente_cobro": round(ventas - cobrado, 2),
        "avance_cobro_pct": round(cobrado / ventas * 100, 1) if ventas else 0,
    })


def pedido_cerrado(pedido_id):
    pedido = fetch_one("SELECT estado FROM pedidos WHERE id = %s", (pedido_id,))
    return bool(pedido) and pedido["estado"] in ("enviado", "entregado")


@ventas_bp.route("/pagos", methods=["GET"])
@admin_required
def listar_pagos():
    estado = (request.args.get("estado") or None)
    pagos = fetch_all(CONSULTA_PAGOS + " WHERE (%s IS NULL OR pg.estado = %s) ORDER BY pg.id DESC", (estado, estado))
    return jsonify([formatear(p) for p in pagos])


@ventas_bp.route("/pagos", methods=["POST"])
@admin_required
def registrar_pago():
    data = request.get_json() or {}
    try:
        pedido_id = int(data.get("pedido_id"))
        monto = float(data.get("monto"))
    except (TypeError, ValueError):
        return jsonify({"error": "Pedido y monto son obligatorios"}), 400
    metodo = data.get("metodo")
    estado = data.get("estado") or "pendiente"
    if metodo not in METODOS or estado not in ESTADOS_PAGO or monto <= 0:
        return jsonify({"error": "Método, estado o monto inválidos"}), 400
    if not fetch_one("SELECT id FROM pedidos WHERE id = %s", (pedido_id,)):
        return jsonify({"error": "Pedido no encontrado"}), 404

    pago_id = execute(
        "INSERT INTO pagos (pedido_id, monto, metodo, estado, fecha) VALUES (%s, %s, %s, %s, %s)",
        (pedido_id, monto, metodo, estado, data.get("fecha") or date.today()),
    )
    sincronizar_estado_pedido(pedido_id)
    return jsonify({"id": pago_id}), 201


@ventas_bp.route("/pagos/<int:pago_id>", methods=["PUT"])
@admin_required
def cambiar_estado_pago(pago_id):
    pago = fetch_one("SELECT pedido_id, estado FROM pagos WHERE id = %s", (pago_id,))
    if not pago:
        return jsonify({"error": "Pago no encontrado"}), 404
    estado = (request.get_json() or {}).get("estado")
    if estado not in ESTADOS_PAGO:
        return jsonify({"error": "Estado inválido"}), 400
    if pago["estado"] == "confirmado" and estado != "confirmado" and pedido_cerrado(pago["pedido_id"]):
        return jsonify({"error": "El pedido ya fue enviado; no se puede quitar un pago confirmado"}), 409

    execute("UPDATE pagos SET estado = %s WHERE id = %s", (estado, pago_id))
    sincronizar_estado_pedido(pago["pedido_id"])
    return jsonify({"mensaje": "Pago actualizado"})


@ventas_bp.route("/pagos/<int:pago_id>", methods=["DELETE"])
@admin_required
def eliminar_pago(pago_id):
    pago = fetch_one("SELECT pedido_id, estado FROM pagos WHERE id = %s", (pago_id,))
    if not pago:
        return jsonify({"error": "Pago no encontrado"}), 404
    if pago["estado"] == "confirmado" and pedido_cerrado(pago["pedido_id"]):
        return jsonify({"error": "El pedido ya fue enviado; no se puede eliminar un pago confirmado"}), 409
    execute("DELETE FROM pagos WHERE id = %s", (pago_id,))
    sincronizar_estado_pedido(pago["pedido_id"])
    return jsonify({"mensaje": "Pago eliminado"})
