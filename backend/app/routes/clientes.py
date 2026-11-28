from flask import Blueprint, request, jsonify
from app.db import fetch_all, fetch_one, execute
from app.utils.auth import admin_required
from app.utils.crud import combinar, actualizar, obligatorio_faltante, limpiar

clientes_bp = Blueprint("clientes", __name__)

CONSULTA = """
SELECT c.id, c.nombre, c.correo, c.ciudad, c.usuario_id,
       (SELECT COUNT(*) FROM pedidos p WHERE p.cliente_id = c.id) AS pedidos
FROM clientes c
"""
CAMPOS_EDITABLES = ["nombre", "correo", "ciudad"]


@clientes_bp.route("/clientes", methods=["GET"])
@admin_required
def listar_clientes():
    q = (request.args.get("q") or "").strip()
    like = f"%{q}%"
    clientes = fetch_all(
        CONSULTA + " WHERE (%s = '' OR c.nombre LIKE %s OR c.correo LIKE %s) ORDER BY c.nombre",
        (q, like, like),
    )
    resumen = {
        "clientes": len(clientes),
        "pedidos_acumulados": sum(c["pedidos"] for c in clientes),
        "con_mas_de_un_pedido": sum(1 for c in clientes if c["pedidos"] > 1),
    }
    return jsonify({"clientes": clientes, "resumen": resumen})


@clientes_bp.route("/clientes/<int:cliente_id>", methods=["GET"])
@admin_required
def obtener_cliente(cliente_id):
    cliente = fetch_one(CONSULTA + " WHERE c.id = %s", (cliente_id,))
    if not cliente:
        return jsonify({"error": "Cliente no encontrado"}), 404
    return jsonify(cliente)


@clientes_bp.route("/clientes", methods=["POST"])
@admin_required
def crear_cliente():
    data = request.get_json() or {}
    nombre = (data.get("nombre") or "").strip()
    if not nombre:
        return jsonify({"error": "El nombre es obligatorio"}), 400
    nuevo_id = execute(
        "INSERT INTO clientes (nombre, correo, ciudad) VALUES (%s, %s, %s)",
        (nombre, limpiar(data.get("correo")), limpiar(data.get("ciudad"))),
    )
    return jsonify({"id": nuevo_id}), 201


@clientes_bp.route("/clientes/<int:cliente_id>", methods=["PUT"])
@admin_required
def actualizar_cliente(cliente_id):
    cliente = fetch_one("SELECT * FROM clientes WHERE id = %s", (cliente_id,))
    if not cliente:
        return jsonify({"error": "Cliente no encontrado"}), 404
    valores = combinar(cliente, request.get_json() or {}, CAMPOS_EDITABLES)
    falta = obligatorio_faltante(valores, {"nombre": "El nombre"})
    if falta:
        return jsonify({"error": falta}), 400
    actualizar("clientes", cliente_id, valores)
    return jsonify({"mensaje": "Cliente actualizado"})


@clientes_bp.route("/clientes/<int:cliente_id>", methods=["DELETE"])
@admin_required
def eliminar_cliente(cliente_id):
    if not fetch_one("SELECT id FROM clientes WHERE id = %s", (cliente_id,)):
        return jsonify({"error": "Cliente no encontrado"}), 404
    if fetch_one("SELECT id FROM pedidos WHERE cliente_id = %s LIMIT 1", (cliente_id,)):
        return jsonify({"error": "El cliente tiene pedidos y no se puede eliminar"}), 409
    execute("DELETE FROM clientes WHERE id = %s", (cliente_id,))
    return jsonify({"mensaje": "Cliente eliminado"})
