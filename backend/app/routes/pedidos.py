from flask import Blueprint, request, jsonify
from app.db import fetch_all, fetch_one, execute, transaccion
from app.utils.auth import admin_required
from app.utils.crud import combinar, actualizar, formatear
from app.services.pedidos_service import guardar_pedido, calcular_lineas, reemplazar_lineas, costo_armado, total_del_pedido, ESTADOS_PEDIDO
from app.services.reservas_service import apartar_pedido, liberar_pedido, asignar_pendientes, evaluar_disponibilidad
from app.services.estado_pedido_service import sincronizar_estado_pedido, faltante_de_pedido, saldo_de_pedido

pedidos_bp = Blueprint("pedidos", __name__)

ESTADOS_EDITABLES = ("pendiente", "en_produccion")
ESTADOS_AUTOMATICOS = ("pendiente", "en_produccion", "pagado")

LISTA_SQL = """
SELECT p.id, p.folio, p.fecha_pedido, p.fecha_entrega, p.total, p.estado, c.nombre AS cliente,
       (SELECT COALESCE(SUM(d.cantidad - d.cantidad_apartada), 0)
        FROM pedido_detalles d WHERE d.pedido_id = p.id) AS faltante,
       EXISTS(SELECT 1 FROM entregas e WHERE e.pedido_id = p.id) AS tiene_entrega,
       EXISTS(SELECT 1 FROM pagos pg WHERE pg.pedido_id = p.id) AS tiene_pagos
FROM pedidos p
JOIN clientes c ON c.id = p.cliente_id
"""


def cambiar_estado(pedido, nuevo):
    if nuevo not in ESTADOS_PEDIDO:
        return "Estado inválido"
    if pedido["estado"] == nuevo:
        return None
    if pedido["estado"] == "entregado":
        return "Un pedido entregado no puede cambiar de estado"
    if nuevo in ESTADOS_AUTOMATICOS:
        return "Ese estado se calcula solo según la producción y los pagos del pedido"

    entrega = fetch_one("SELECT id, estado FROM entregas WHERE pedido_id = %s", (pedido["id"],))
    if nuevo in ("enviado", "entregado"):
        if faltante_de_pedido(pedido["id"]) > 0:
            return "Aún faltan piezas por fabricar para este pedido"
        if saldo_de_pedido(pedido["id"]) > 0:
            return "El pedido aún tiene saldo pendiente de cobro"
        if not entrega:
            return "Primero planea la entrega con el botón Entrega"
        if nuevo == "enviado":
            execute(
                "UPDATE entregas SET estado = 'en_ruta', fecha_envio = COALESCE(fecha_envio, CURDATE()) WHERE id = %s",
                (entrega["id"],),
            )
        else:
            execute(
                """UPDATE entregas SET estado = 'entregado', fecha_envio = COALESCE(fecha_envio, CURDATE()),
                          fecha_entrega = COALESCE(fecha_entrega, CURDATE()) WHERE id = %s""",
                (entrega["id"],),
            )

    execute("UPDATE pedidos SET estado = %s WHERE id = %s", (nuevo, pedido["id"]))
    return None


@pedidos_bp.route("/pedidos", methods=["GET"])
@admin_required
def listar_pedidos():
    q = (request.args.get("q") or "").strip()
    estado = (request.args.get("estado") or "").strip()
    like = f"%{q}%"
    pedidos = fetch_all(
        LISTA_SQL + """
WHERE (%s = '' OR p.folio LIKE %s OR c.nombre LIKE %s)
  AND (%s = '' OR p.estado = %s)
ORDER BY p.id DESC
""",
        (q, like, like, estado, estado),
    )
    for pedido in pedidos:
        pedido["faltante"] = int(pedido["faltante"])
        pedido["tiene_entrega"] = bool(pedido["tiene_entrega"])
        pedido["tiene_pagos"] = bool(pedido["tiene_pagos"])
    resumen = {
        "pedidos": len(pedidos),
        "monto": round(sum(float(p["total"]) for p in pedidos), 2),
    }
    return jsonify({"pedidos": pedidos, "resumen": resumen})


@pedidos_bp.route("/pedidos/<int:pedido_id>", methods=["GET"])
@admin_required
def obtener_pedido(pedido_id):
    pedido = fetch_one("SELECT * FROM pedidos WHERE id = %s", (pedido_id,))
    if not pedido:
        return jsonify({"error": "Pedido no encontrado"}), 404
    detalles = fetch_all(
        """SELECT d.producto_id, pr.nombre AS producto, d.cantidad, d.cantidad_apartada,
                  d.cantidad - d.cantidad_apartada AS faltante, d.precio_unitario
           FROM pedido_detalles d
           JOIN productos pr ON pr.id = d.producto_id
           WHERE d.pedido_id = %s""",
        (pedido_id,),
    )
    pagos = fetch_all(
        "SELECT id, monto, metodo, estado, fecha FROM pagos WHERE pedido_id = %s",
        (pedido_id,),
    )
    entrega = fetch_one(
        """SELECT id, direccion, paqueteria, numero_guia, fecha_envio, fecha_entrega,
                  estado, calificacion, dano_traslado
           FROM entregas WHERE pedido_id = %s""",
        (pedido_id,),
    )
    return jsonify({
        "pedido": formatear(pedido),
        "detalles": detalles,
        "pagos": pagos,
        "entrega": formatear(entrega),
    })


@pedidos_bp.route("/pedidos", methods=["POST"])
@admin_required
def crear_pedido():
    data = request.get_json() or {}
    try:
        with transaccion():
            resultado, error = guardar_pedido(
                data.get("cliente_id"),
                data.get("armado_opcional"),
                data.get("fecha_entrega"),
                data.get("items") or [],
                (data.get("direccion_entrega") or "").strip()[:300] or None,
            )
            if error:
                return jsonify({"error": error}), 400
        return jsonify(resultado), 201
    except Exception:
        return jsonify({"error": "No se pudo crear el pedido. No se guardaron cambios."}), 500


@pedidos_bp.route("/pedidos/<int:pedido_id>", methods=["PUT"])
@admin_required
def actualizar_pedido(pedido_id):
    pedido = fetch_one("SELECT * FROM pedidos WHERE id = %s", (pedido_id,))
    if not pedido:
        return jsonify({"error": "Pedido no encontrado"}), 404

    data = request.get_json() or {}
    if "estado" in data and len(data) > 1:
        return jsonify({"error": "Cambia el estado en una operación separada de la edición del pedido."}), 400
    if "estado" in data:
        try:
            with transaccion():
                error = cambiar_estado(pedido, data["estado"])
                if error:
                    return jsonify({"error": error}), 409
        except Exception:
            return jsonify({"error": "No se pudo cambiar el estado del pedido."}), 500
        pedido = fetch_one("SELECT * FROM pedidos WHERE id = %s", (pedido_id,))
        if len(data) == 1:
            return jsonify({"mensaje": "Estado actualizado"})

    valores = combinar(pedido, data, ["armado_opcional", "fecha_entrega", "direccion_entrega"])
    avisos = []
    liberados = []
    cambia_armado = bool(valores["armado_opcional"]) != bool(pedido["armado_opcional"])

    if "items" in data or cambia_armado:
        if pedido["estado"] not in ESTADOS_EDITABLES:
            return jsonify({"error": "Solo se pueden cambiar productos o armado de pedidos pendientes"}), 409
        if fetch_one("SELECT id FROM pagos WHERE pedido_id = %s LIMIT 1", (pedido_id,)):
            return jsonify({"error": "No se pueden modificar productos o armado mientras el pedido tenga registros de pago. Gestiona primero esos pagos."}), 409

    subtotal = pedido["subtotal"]
    descuento = pedido["descuento"]
    resumen = None

    if "items" in data:
        if not isinstance(data["items"], list) or not data["items"]:
            return jsonify({"error": "El pedido necesita al menos un producto"}), 400
        resumen, error = calcular_lineas(data["items"])
        if error:
            return jsonify({"error": error}), 400

    try:
        with transaccion():
            if "items" in data:
                # Primero libera las reservas actuales para que la disponibilidad
                # se calcule con el inventario real que tendrá la edición.
                liberados = liberar_pedido(pedido_id)
                avisos = evaluar_disponibilidad(resumen["lineas"])
                reemplazar_lineas(pedido_id, resumen)
                subtotal = resumen["subtotal"]
                descuento = resumen["descuento"]

            valores["subtotal"] = subtotal
            valores["descuento"] = descuento
            valores["costo_armado"] = costo_armado(valores["armado_opcional"])
            valores["total"] = total_del_pedido(subtotal, descuento, valores["armado_opcional"])
            actualizar("pedidos", pedido_id, valores)

            if "items" in data:
                apartar_pedido(pedido_id)
                for producto_id in liberados:
                    asignar_pendientes(producto_id)
            if "items" in data or cambia_armado:
                sincronizar_estado_pedido(pedido_id)
    except Exception:
        return jsonify({"error": "No se pudo actualizar el pedido. Se conservaron los datos y existencias anteriores."}), 500
    return jsonify({"mensaje": "Pedido actualizado", "avisos": avisos})


@pedidos_bp.route("/pedidos/<int:pedido_id>", methods=["DELETE"])
@admin_required
def eliminar_pedido(pedido_id):
    pedido = fetch_one("SELECT id, folio, estado FROM pedidos WHERE id = %s", (pedido_id,))
    if not pedido:
        return jsonify({"error": "Pedido no encontrado"}), 404
    if pedido["estado"] not in ESTADOS_EDITABLES:
        return jsonify({"error": "Solo se pueden eliminar pedidos pendientes o en producción"}), 409
    if fetch_one("SELECT id FROM pagos WHERE pedido_id = %s LIMIT 1", (pedido_id,)):
        return jsonify({"error": "No se puede eliminar un pedido con registros de pago. Conserva el historial financiero."}), 409
    if fetch_one("SELECT id FROM entregas WHERE pedido_id = %s LIMIT 1", (pedido_id,)):
        return jsonify({"error": "No se puede eliminar un pedido que ya tiene una entrega registrada."}), 409

    try:
        with transaccion():
            liberados = liberar_pedido(pedido_id)
            execute("DELETE FROM pedidos WHERE id = %s", (pedido_id,))
            for producto_id in liberados:
                asignar_pendientes(producto_id)
    except Exception:
        return jsonify({"error": "No se pudo eliminar el pedido. No se modificaron las existencias."}), 500
    return jsonify({"mensaje": "Pedido eliminado y existencias liberadas"})
