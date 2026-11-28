from flask import Blueprint, request, jsonify
from app.db import fetch_all
from app.utils.auth import admin_required
from app.services.inventario_service import registrar_movimiento
from app.services.reservas_service import asignar_pendientes

inventario_bp = Blueprint("inventario", __name__)

TIPOS_MOVIMIENTO = ("entrada", "salida")


@inventario_bp.route("/inventario", methods=["GET"])
@admin_required
def existencias():
    productos = fetch_all("""
SELECT pr.id, pr.sku, pr.nombre, pr.stock, pr.stock_minimo,
       COALESCE((SELECT SUM(d.cantidad_apartada)
                 FROM pedido_detalles d
                 JOIN pedidos p ON p.id = d.pedido_id
                 WHERE d.producto_id = pr.id AND p.estado NOT IN ('enviado', 'entregado')), 0) AS apartado,
       COALESCE((SELECT SUM(d.cantidad - d.cantidad_apartada)
                 FROM pedido_detalles d
                 WHERE d.producto_id = pr.id), 0) AS faltante_pedidos,
       CASE
         WHEN pr.stock = 0 THEN 'agotado'
         WHEN pr.stock < pr.stock_minimo THEN 'stock_bajo'
         ELSE 'disponible'
       END AS estado
FROM productos pr
ORDER BY pr.nombre
""")
    for producto in productos:
        producto["apartado"] = int(producto["apartado"])
        producto["faltante_pedidos"] = int(producto["faltante_pedidos"])
    return jsonify(productos)


@inventario_bp.route("/inventario/reposicion", methods=["GET"])
@admin_required
def reposicion():
    productos = fetch_all("""
SELECT id, sku, nombre, stock, stock_minimo, (stock_minimo - stock) AS faltante
FROM productos
WHERE stock < stock_minimo
ORDER BY faltante DESC
""")
    return jsonify(productos)


@inventario_bp.route("/inventario/movimientos", methods=["GET"])
@admin_required
def listar_movimientos():
    producto_id = request.args.get("producto_id") or None
    movimientos = fetch_all(
        """SELECT m.id, m.producto_id, pr.nombre AS producto, m.tipo, m.cantidad, m.motivo, m.fecha
           FROM movimientos_inventario m
           JOIN productos pr ON pr.id = m.producto_id
           WHERE (%s IS NULL OR m.producto_id = %s)
           ORDER BY m.id DESC""",
        (producto_id, producto_id),
    )
    return jsonify(movimientos)


@inventario_bp.route("/inventario/movimientos", methods=["POST"])
@admin_required
def registrar():
    data = request.get_json() or {}
    tipo = data.get("tipo")
    try:
        cantidad = int(data.get("cantidad"))
        producto_id = int(data.get("producto_id"))
    except (TypeError, ValueError):
        return jsonify({"error": "Producto y cantidad son obligatorios"}), 400
    if tipo not in TIPOS_MOVIMIENTO or cantidad < 1:
        return jsonify({"error": "Tipo o cantidad inválidos"}), 400

    error = registrar_movimiento(producto_id, tipo, cantidad, (data.get("motivo") or "").strip())
    if error:
        return jsonify({"error": error}), 400
    if tipo == "entrada":
        asignar_pendientes(producto_id)
    return jsonify({"mensaje": "Movimiento registrado"}), 201
