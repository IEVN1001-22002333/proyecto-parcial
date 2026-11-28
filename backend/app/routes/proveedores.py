import math
from datetime import date
from flask import Blueprint, request, jsonify
from app.db import fetch_all, fetch_one, execute, transaccion
from app.utils.auth import admin_required
from app.utils.crud import combinar, actualizar, obligatorio_faltante
from app.services.errores import ErrorInventario
from app.services.materias_service import registrar_movimiento_materia

proveedores_bp = Blueprint("proveedores", __name__)

COLUMNAS = "id, nombre, material_suministrado, correo, dias_entrega, estado"
CAMPOS_EDITABLES = ["nombre", "material_suministrado", "correo", "dias_entrega", "estado"]
ESTADOS = ("activo", "revisar")


@proveedores_bp.route("/proveedores", methods=["GET"])
@admin_required
def listar_proveedores():
    q = (request.args.get("q") or "").strip()
    like = f"%{q}%"
    proveedores = fetch_all(
        f"SELECT {COLUMNAS} FROM proveedores WHERE (%s = '' OR nombre LIKE %s) ORDER BY nombre",
        (q, like),
    )
    return jsonify(proveedores)


@proveedores_bp.route("/proveedores/<int:proveedor_id>", methods=["GET"])
@admin_required
def obtener_proveedor(proveedor_id):
    proveedor = fetch_one(f"SELECT {COLUMNAS} FROM proveedores WHERE id = %s", (proveedor_id,))
    if not proveedor:
        return jsonify({"error": "Proveedor no encontrado"}), 404
    return jsonify(proveedor)


@proveedores_bp.route("/proveedores", methods=["POST"])
@admin_required
def crear_proveedor():
    data = request.get_json() or {}
    nombre = (data.get("nombre") or "").strip()
    if not nombre:
        return jsonify({"error": "El nombre es obligatorio"}), 400
    estado = data.get("estado") or "activo"
    if estado not in ESTADOS:
        return jsonify({"error": "Estado inválido"}), 400
    nuevo_id = execute(
        "INSERT INTO proveedores (nombre, material_suministrado, correo, dias_entrega, estado) VALUES (%s, %s, %s, %s, %s)",
        (nombre, data.get("material_suministrado"), data.get("correo"), data.get("dias_entrega"), estado),
    )
    return jsonify({"id": nuevo_id}), 201


@proveedores_bp.route("/proveedores/<int:proveedor_id>", methods=["PUT"])
@admin_required
def actualizar_proveedor(proveedor_id):
    proveedor = fetch_one(f"SELECT {COLUMNAS} FROM proveedores WHERE id = %s", (proveedor_id,))
    if not proveedor:
        return jsonify({"error": "Proveedor no encontrado"}), 404
    valores = combinar(proveedor, request.get_json() or {}, CAMPOS_EDITABLES)
    falta = obligatorio_faltante(valores, {"nombre": "El nombre"})
    if falta:
        return jsonify({"error": falta}), 400
    if valores["estado"] not in ESTADOS:
        return jsonify({"error": "Estado inválido"}), 400
    actualizar("proveedores", proveedor_id, valores)
    return jsonify({"mensaje": "Proveedor actualizado"})


@proveedores_bp.route("/proveedores/<int:proveedor_id>", methods=["DELETE"])
@admin_required
def eliminar_proveedor(proveedor_id):
    if not fetch_one("SELECT id FROM proveedores WHERE id = %s", (proveedor_id,)):
        return jsonify({"error": "Proveedor no encontrado"}), 404
    if fetch_one("SELECT id FROM compras WHERE proveedor_id = %s LIMIT 1", (proveedor_id,)):
        return jsonify({"error": "El proveedor tiene compras y no se puede eliminar"}), 409
    execute("DELETE FROM proveedores WHERE id = %s", (proveedor_id,))
    return jsonify({"mensaje": "Proveedor eliminado"})


@proveedores_bp.route("/compras", methods=["GET"])
@admin_required
def listar_compras():
    proveedor_id = request.args.get("proveedor_id") or None
    compras = fetch_all(
        """SELECT cp.id, cp.proveedor_id, pv.nombre AS proveedor, cp.materia_id, mp.nombre AS materia,
                  cp.cantidad, cp.costo_total, cp.fecha
           FROM compras cp
           JOIN proveedores pv ON pv.id = cp.proveedor_id
           JOIN materias_primas mp ON mp.id = cp.materia_id
           WHERE (%s IS NULL OR cp.proveedor_id = %s)
           ORDER BY cp.fecha DESC, cp.id DESC""",
        (proveedor_id, proveedor_id),
    )
    return jsonify(compras)


@proveedores_bp.route("/compras", methods=["POST"])
@admin_required
def registrar_compra():
    data = request.get_json() or {}
    try:
        proveedor_id = int(data.get("proveedor_id"))
        materia_id = int(data.get("materia_id"))
        cantidad = float(data.get("cantidad"))
        costo_total = float(data.get("costo_total"))
    except (TypeError, ValueError):
        return jsonify({"error": "Proveedor, materia, cantidad y costo son obligatorios"}), 400
    if not math.isfinite(cantidad) or cantidad <= 0 or costo_total < 0:
        return jsonify({"error": "Cantidad o costo inválidos"}), 400
    if not fetch_one("SELECT id FROM proveedores WHERE id = %s", (proveedor_id,)):
        return jsonify({"error": "Proveedor no encontrado"}), 404
    materia = fetch_one("SELECT largo_cm FROM materias_primas WHERE id = %s", (materia_id,))
    if not materia:
        return jsonify({"error": "Materia prima no encontrada"}), 404
    if materia["largo_cm"] is not None:
        # Materia con medida estándar (tablas, hojas…): solo se compran piezas completas.
        if cantidad != int(cantidad):
            return jsonify({"error": "Esta materia se compra por pieza completa; la cantidad debe ser un número entero"}), 400
        cantidad = int(cantidad)

    with transaccion():
        compra_id = execute(
            "INSERT INTO compras (proveedor_id, materia_id, cantidad, costo_total, fecha) VALUES (%s, %s, %s, %s, %s)",
            (proveedor_id, materia_id, cantidad, costo_total, data.get("fecha") or date.today()),
        )
        registrar_movimiento_materia(materia_id, "entrada", cantidad, f"Compra {compra_id}")
    return jsonify({"id": compra_id}), 201


@proveedores_bp.route("/compras/<int:compra_id>", methods=["DELETE"])
@admin_required
def eliminar_compra(compra_id):
    compra = fetch_one("SELECT materia_id, cantidad FROM compras WHERE id = %s", (compra_id,))
    if not compra:
        return jsonify({"error": "Compra no encontrada"}), 404
    try:
        with transaccion():
            registrar_movimiento_materia(compra["materia_id"], "salida", compra["cantidad"], f"Compra {compra_id} revertida")
            execute("DELETE FROM compras WHERE id = %s", (compra_id,))
    except ErrorInventario:
        return jsonify({"error": "No se puede revertir la compra: la materia ya se consumió"}), 409
    return jsonify({"mensaje": "Compra eliminada"})
