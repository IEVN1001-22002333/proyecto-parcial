from app.config import Config
from app.db import fetch_one, execute
from app.services.reservas_service import apartar_pedido, evaluar_disponibilidad
from app.services.estado_pedido_service import sincronizar_estado_pedido

ESTADOS_PEDIDO = ("pendiente", "en_produccion", "pagado", "enviado", "entregado")
DESCUENTO_MAYOREO = 0.05
PIEZAS_MINIMAS_MAYOREO = 2


def calcular_lineas(items):
    lineas = []
    subtotal = 0.0
    piezas = 0
    for item in items:
        try:
            producto_id = int(item.get("producto_id"))
            cantidad = int(item.get("cantidad"))
        except (TypeError, ValueError, AttributeError):
            return None, "Cada item necesita producto_id y cantidad"
        if cantidad < 1:
            return None, "La cantidad debe ser mayor a 0"
        producto = fetch_one("SELECT id, precio_base, activo FROM productos WHERE id = %s", (producto_id,))
        if not producto or not producto["activo"]:
            return None, f"El producto {producto_id} no está disponible"
        precio = float(producto["precio_base"])
        lineas.append({"producto_id": producto_id, "cantidad": cantidad, "precio_unitario": precio})
        subtotal += precio * cantidad
        piezas += cantidad
    descuento = round(subtotal * DESCUENTO_MAYOREO, 2) if piezas >= PIEZAS_MINIMAS_MAYOREO else 0.0
    resumen = {
        "lineas": lineas,
        "subtotal": round(subtotal, 2),
        "descuento": descuento,
        "total": round(subtotal - descuento, 2),
    }
    return resumen, None


def costo_armado(armado_opcional):
    return round(Config.COSTO_ARMADO, 2) if armado_opcional else 0.0


def total_del_pedido(subtotal, descuento, armado_opcional):
    return round(float(subtotal) - float(descuento) + costo_armado(armado_opcional), 2)


def reemplazar_lineas(pedido_id, resumen):
    execute("DELETE FROM pedido_detalles WHERE pedido_id = %s", (pedido_id,))
    for linea in resumen["lineas"]:
        execute(
            "INSERT INTO pedido_detalles (pedido_id, producto_id, cantidad, precio_unitario) VALUES (%s, %s, %s, %s)",
            (pedido_id, linea["producto_id"], linea["cantidad"], linea["precio_unitario"]),
        )


def asignar_folio(pedido_id):
    """Asigna un folio legible y único sin asumir que el ID determina uno libre."""
    numero = 1000 + int(pedido_id)
    while True:
        folio = f"#{numero}"
        existente = fetch_one(
            "SELECT id FROM pedidos WHERE folio = %s AND id <> %s LIMIT 1",
            (folio, pedido_id),
        )
        if not existente:
            execute("UPDATE pedidos SET folio = %s WHERE id = %s", (folio, pedido_id))
            return folio
        numero += 1


def guardar_pedido(cliente_id, armado_opcional, fecha_entrega, items, direccion_entrega=None):
    if not fetch_one("SELECT id FROM clientes WHERE id = %s", (cliente_id,)):
        return None, "Cliente no encontrado"
    if not items:
        return None, "El pedido necesita al menos un producto"

    resumen, error = calcular_lineas(items)
    if error:
        return None, error

    avisos = evaluar_disponibilidad(resumen["lineas"])
    armado = costo_armado(armado_opcional)
    total = total_del_pedido(resumen["subtotal"], resumen["descuento"], armado_opcional)

    pedido_id = execute(
        """INSERT INTO pedidos (cliente_id, armado_opcional, fecha_pedido, fecha_entrega, direccion_entrega,
                                 subtotal, descuento, costo_armado, total)
           VALUES (%s, %s, CURDATE(), %s, %s, %s, %s, %s, %s)""",
        (cliente_id, int(bool(armado_opcional)), fecha_entrega or None, direccion_entrega,
         resumen["subtotal"], resumen["descuento"], armado, total),
    )
    asignar_folio(pedido_id)
    reemplazar_lineas(pedido_id, resumen)
    apartar_pedido(pedido_id)
    sincronizar_estado_pedido(pedido_id)
    return {"id": pedido_id, "avisos": avisos}, None


def ventas_entre(inicio, fin):
    fila = fetch_one(
        "SELECT COALESCE(SUM(total), 0) AS total FROM pedidos WHERE fecha_pedido >= %s AND fecha_pedido < %s",
        (inicio, fin),
    )
    return float(fila["total"])
