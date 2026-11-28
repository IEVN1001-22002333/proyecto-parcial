from flask import Blueprint, request, jsonify
from app.db import fetch_all, fetch_one, execute
from app.utils.auth import admin_required
from app.utils.crud import combinar, actualizar, obligatorio_faltante, limpiar

empleados_bp = Blueprint("empleados", __name__)

COLUMNAS = "id, nombre, puesto, area, fecha_ingreso, estado"
CAMPOS_EDITABLES = ["nombre", "puesto", "area", "fecha_ingreso", "estado"]
ESTADOS = ("activo", "prueba", "baja")


@empleados_bp.route("/empleados", methods=["GET"])
@admin_required
def listar_empleados():
    q = (request.args.get("q") or "").strip()
    like = f"%{q}%"
    empleados = fetch_all(
        """SELECT e.id, e.nombre, e.puesto, e.area, e.fecha_ingreso, e.estado,
                  COALESCE((
                    SELECT GROUP_CONCAT(CONCAT('Orden #', o.id, ' · ', pr.nombre) ORDER BY o.id SEPARATOR ', ')
                    FROM orden_empleados oe
                    JOIN ordenes_produccion o ON o.id = oe.orden_id AND o.etapa <> 'terminado'
                    JOIN productos pr ON pr.id = o.producto_id
                    WHERE oe.empleado_id = e.id
                  ), 'Libre') AS trabajando_en
           FROM empleados e
           WHERE (%s = '' OR e.nombre LIKE %s)
           ORDER BY e.nombre""",
        (q, like),
    )
    return jsonify(empleados)


@empleados_bp.route("/empleados/<int:empleado_id>", methods=["GET"])
@admin_required
def obtener_empleado(empleado_id):
    empleado = fetch_one(f"SELECT {COLUMNAS} FROM empleados WHERE id = %s", (empleado_id,))
    if not empleado:
        return jsonify({"error": "Empleado no encontrado"}), 404
    return jsonify(empleado)


@empleados_bp.route("/empleados", methods=["POST"])
@admin_required
def crear_empleado():
    data = request.get_json() or {}
    nombre = (data.get("nombre") or "").strip()
    puesto = (data.get("puesto") or "").strip()
    estado = data.get("estado") or "activo"
    if not nombre or not puesto:
        return jsonify({"error": "Nombre y puesto son obligatorios"}), 400
    if estado not in ESTADOS:
        return jsonify({"error": "Estado inválido"}), 400
    nuevo_id = execute(
        "INSERT INTO empleados (nombre, puesto, area, fecha_ingreso, estado) VALUES (%s, %s, %s, %s, %s)",
        (nombre, puesto, limpiar(data.get("area")), limpiar(data.get("fecha_ingreso")), estado),
    )
    return jsonify({"id": nuevo_id}), 201


@empleados_bp.route("/empleados/<int:empleado_id>", methods=["PUT"])
@admin_required
def actualizar_empleado(empleado_id):
    empleado = fetch_one(f"SELECT {COLUMNAS} FROM empleados WHERE id = %s", (empleado_id,))
    if not empleado:
        return jsonify({"error": "Empleado no encontrado"}), 404
    valores = combinar(empleado, request.get_json() or {}, CAMPOS_EDITABLES)
    falta = obligatorio_faltante(valores, {"nombre": "El nombre", "puesto": "El puesto"})
    if falta:
        return jsonify({"error": falta}), 400
    if valores["estado"] not in ESTADOS:
        return jsonify({"error": "Estado inválido"}), 400
    actualizar("empleados", empleado_id, valores)
    return jsonify({"mensaje": "Empleado actualizado"})


@empleados_bp.route("/empleados/<int:empleado_id>", methods=["DELETE"])
@admin_required
def eliminar_empleado(empleado_id):
    if not fetch_one("SELECT id FROM empleados WHERE id = %s", (empleado_id,)):
        return jsonify({"error": "Empleado no encontrado"}), 404
    execute("DELETE FROM empleados WHERE id = %s", (empleado_id,))
    return jsonify({"mensaje": "Empleado eliminado"})
