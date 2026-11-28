from datetime import date
from flask import Blueprint, request, jsonify
from app.db import fetch_all, fetch_one, execute, transaccion
from app.utils.auth import admin_required
from app.services.inventario_service import registrar_movimiento
from app.services.errores import ErrorInventario
from app.services.materias_service import planear_consumo, consumir_para_orden, restaurar_consumo
from app.services.produccion_service import piezas_por_fabricar
from app.services.reservas_service import asignar_pendientes

produccion_bp = Blueprint("produccion", __name__)

ETAPAS = ("por_iniciar", "en_proceso", "terminado")
CONSULTA = """
SELECT o.id, o.producto_id, pr.nombre AS producto, o.piezas, o.etapa, o.fecha_inicio, o.fecha_fin
FROM ordenes_produccion o
JOIN productos pr ON pr.id = o.producto_id
"""


def empleados_por_orden():
    asignados = fetch_all(
        """SELECT oe.orden_id, e.id, e.nombre
           FROM orden_empleados oe
           JOIN empleados e ON e.id = oe.empleado_id
           ORDER BY e.nombre"""
    )
    agrupados = {}
    for fila in asignados:
        agrupados.setdefault(fila["orden_id"], []).append({"id": fila["id"], "nombre": fila["nombre"]})
    return agrupados


@produccion_bp.route("/produccion", methods=["GET"])
@admin_required
def tablero():
    ordenes = fetch_all(CONSULTA + " ORDER BY o.id DESC")
    asignados = empleados_por_orden()
    tablero = {etapa: [] for etapa in ETAPAS}
    for orden in ordenes:
        orden["empleados"] = asignados.get(orden["id"], [])
        tablero[orden["etapa"]].append(orden)
    return jsonify(tablero)


@produccion_bp.route("/produccion/por-fabricar", methods=["GET"])
@admin_required
def por_fabricar():
    return jsonify(piezas_por_fabricar())


@produccion_bp.route("/produccion/recetas", methods=["GET"])
@admin_required
def recetas():
    filas = fetch_all(
        """SELECT pr.id AS producto_id, pr.nombre AS producto, mp.id AS materia_id, mp.nombre AS materia,
                  mp.unidad, mp.existencia, mp.largo_cm AS materia_largo_cm, mp.ancho_cm AS materia_ancho_cm,
                  pm.largo_cm, pm.ancho_cm, pm.piezas, pm.cantidad
           FROM productos pr
           LEFT JOIN producto_materiales pm ON pm.producto_id = pr.id
           LEFT JOIN materias_primas mp ON mp.id = pm.materia_id
           WHERE pr.activo = 1
           ORDER BY pr.nombre, mp.nombre"""
    )
    productos = {}
    for fila in filas:
        producto = productos.setdefault(
            fila["producto_id"], {"producto_id": fila["producto_id"], "producto": fila["producto"], "materiales": []}
        )
        if fila["materia_id"]:
            producto["materiales"].append({
                "materia_id": fila["materia_id"],
                "materia": fila["materia"],
                "unidad": fila["unidad"],
                "existencia": float(fila["existencia"]),
                "piezas": fila["piezas"],
                "materia_largo_cm": float(fila["materia_largo_cm"]) if fila["materia_largo_cm"] is not None else None,
                "materia_ancho_cm": float(fila["materia_ancho_cm"]) if fila["materia_ancho_cm"] is not None else None,
                "largo_cm": float(fila["largo_cm"]) if fila["largo_cm"] is not None else None,
                "ancho_cm": float(fila["ancho_cm"]) if fila["ancho_cm"] is not None else None,
                "cantidad": float(fila["cantidad"]),
            })
    return jsonify(list(productos.values()))


@produccion_bp.route("/produccion/<int:orden_id>/consumo", methods=["GET"])
@admin_required
def consumo_orden(orden_id):
    orden = fetch_one(CONSULTA + " WHERE o.id = %s", (orden_id,))
    if not orden:
        return jsonify({"error": "Orden no encontrada"}), 404
    materiales = fetch_all(
        """SELECT mp.nombre AS materia, mp.unidad, mp.largo_cm AS materia_largo_cm, mp.ancho_cm AS materia_ancho_cm,
                  pm.largo_cm, pm.ancho_cm, pm.piezas, om.cantidad AS total
           FROM ordenes_materiales om
           JOIN materias_primas mp ON mp.id = om.materia_id
           LEFT JOIN producto_materiales pm ON pm.producto_id = %s AND pm.materia_id = om.materia_id
           WHERE om.orden_id = %s
           ORDER BY mp.nombre""",
        (orden["producto_id"], orden_id),
    )
    resultado = []
    for material in materiales:
        total = float(material["total"])
        resultado.append({
            "materia": material["materia"],
            "unidad": material["unidad"],
            "materia_largo_cm": float(material["materia_largo_cm"]) if material["materia_largo_cm"] is not None else None,
            "materia_ancho_cm": float(material["materia_ancho_cm"]) if material["materia_ancho_cm"] is not None else None,
            "piezas": material["piezas"],
            "largo_cm": float(material["largo_cm"]) if material["largo_cm"] is not None else None,
            "ancho_cm": float(material["ancho_cm"]) if material["ancho_cm"] is not None else None,
            "por_pieza": total / orden["piezas"],
            "total": total,
        })
    return jsonify({"orden": {"id": orden["id"], "producto": orden["producto"], "piezas": orden["piezas"]}, "materiales": resultado})


@produccion_bp.route("/produccion", methods=["POST"])
@admin_required
def crear_orden():
    data = request.get_json() or {}
    try:
        producto_id = int(data.get("producto_id"))
        piezas = int(data.get("piezas"))
    except (TypeError, ValueError):
        return jsonify({"error": "Producto y piezas son obligatorios"}), 400
    if piezas < 1:
        return jsonify({"error": "Las piezas deben ser mayores a 0"}), 400
    if not fetch_one("SELECT id FROM productos WHERE id = %s", (producto_id,)):
        return jsonify({"error": "Producto no encontrado"}), 404

    # Todo en una transacción: primero se confirma que alcanza la materia prima y
    # solo entonces se crea la orden y se consume. Si algo falla, no queda nada a medias.
    try:
        with transaccion():
            planes, error = planear_consumo(producto_id, piezas)
            if error:
                raise ErrorInventario(error)
            orden_id = execute(
                "INSERT INTO ordenes_produccion (producto_id, piezas) VALUES (%s, %s)",
                (producto_id, piezas),
            )
            consumir_para_orden(orden_id, planes)
    except ErrorInventario as e:
        return jsonify({"error": str(e)}), 409
    return jsonify({"id": orden_id}), 201


@produccion_bp.route("/produccion/<int:orden_id>", methods=["PUT"])
@admin_required
def cambiar_etapa(orden_id):
    orden = fetch_one("SELECT * FROM ordenes_produccion WHERE id = %s", (orden_id,))
    if not orden:
        return jsonify({"error": "Orden no encontrada"}), 404

    etapa = (request.get_json() or {}).get("etapa")
    if etapa not in ETAPAS:
        return jsonify({"error": "Etapa inválida"}), 400
    if orden["etapa"] == "terminado" and etapa != "terminado":
        return jsonify({"error": "Una orden terminada no puede regresar"}), 409

    if etapa == "terminado" and orden["etapa"] != "terminado":
        error = registrar_movimiento(
            orden["producto_id"], "entrada", orden["piezas"], f"Orden de producción {orden_id} terminada"
        )
        if error:
            return jsonify({"error": error}), 400
        execute(
            "UPDATE ordenes_produccion SET etapa = %s, fecha_fin = %s WHERE id = %s",
            (etapa, date.today(), orden_id),
        )
        asignar_pendientes(orden["producto_id"])
    else:
        fecha_inicio = orden["fecha_inicio"]
        if etapa == "en_proceso" and not fecha_inicio:
            fecha_inicio = date.today()
        execute(
            "UPDATE ordenes_produccion SET etapa = %s, fecha_inicio = %s WHERE id = %s",
            (etapa, fecha_inicio, orden_id),
        )
    return jsonify({"mensaje": "Etapa actualizada"})


@produccion_bp.route("/produccion/<int:orden_id>/empleados", methods=["POST"])
@admin_required
def asignar_empleado(orden_id):
    orden = fetch_one("SELECT etapa FROM ordenes_produccion WHERE id = %s", (orden_id,))
    if not orden:
        return jsonify({"error": "Orden no encontrada"}), 404
    if orden["etapa"] == "terminado":
        return jsonify({"error": "No se puede asignar personal a una orden terminada"}), 409

    try:
        empleado_id = int((request.get_json() or {}).get("empleado_id"))
    except (TypeError, ValueError):
        return jsonify({"error": "Selecciona un empleado"}), 400
    empleado = fetch_one("SELECT id, estado FROM empleados WHERE id = %s", (empleado_id,))
    if not empleado:
        return jsonify({"error": "Empleado no encontrado"}), 404
    if empleado["estado"] == "baja":
        return jsonify({"error": "El empleado está dado de baja"}), 409
    if fetch_one(
        "SELECT orden_id FROM orden_empleados WHERE orden_id = %s AND empleado_id = %s",
        (orden_id, empleado_id),
    ):
        return jsonify({"error": "El empleado ya está asignado a esta orden"}), 409

    execute("INSERT INTO orden_empleados (orden_id, empleado_id) VALUES (%s, %s)", (orden_id, empleado_id))
    return jsonify({"mensaje": "Empleado asignado"}), 201


@produccion_bp.route("/produccion/<int:orden_id>/empleados/<int:empleado_id>", methods=["DELETE"])
@admin_required
def quitar_empleado(orden_id, empleado_id):
    if not fetch_one(
        "SELECT orden_id FROM orden_empleados WHERE orden_id = %s AND empleado_id = %s",
        (orden_id, empleado_id),
    ):
        return jsonify({"error": "La asignación no existe"}), 404
    execute("DELETE FROM orden_empleados WHERE orden_id = %s AND empleado_id = %s", (orden_id, empleado_id))
    return jsonify({"mensaje": "Empleado quitado de la orden"})


@produccion_bp.route("/produccion/<int:orden_id>", methods=["DELETE"])
@admin_required
def eliminar_orden(orden_id):
    orden = fetch_one("SELECT etapa FROM ordenes_produccion WHERE id = %s", (orden_id,))
    if not orden:
        return jsonify({"error": "Orden no encontrada"}), 404
    if orden["etapa"] != "por_iniciar":
        return jsonify({"error": "Solo se pueden eliminar órdenes por iniciar"}), 409
    error = restaurar_consumo(orden_id)
    if error:
        return jsonify({"error": error}), 409
    execute("DELETE FROM ordenes_produccion WHERE id = %s", (orden_id,))
    return jsonify({"mensaje": "Orden eliminada y materia prima regresada"})
