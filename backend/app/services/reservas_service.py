from app.db import fetch_all, fetch_one, execute
from app.services.inventario_service import registrar_movimiento
from app.services.estado_pedido_service import sincronizar_estado_pedido


def apartar_linea(detalle_id, producto_id, pendiente, folio):
    producto = fetch_one("SELECT stock FROM productos WHERE id = %s FOR UPDATE", (producto_id,))
    tomar = min(int(producto["stock"]), pendiente)
    if tomar <= 0:
        return 0
    registrar_movimiento(producto_id, "salida", tomar, f"Apartado pedido {folio}")
    execute(
        "UPDATE pedido_detalles SET cantidad_apartada = cantidad_apartada + %s WHERE id = %s",
        (tomar, detalle_id),
    )
    return tomar


def apartar_pedido(pedido_id):
    pedido = fetch_one("SELECT folio FROM pedidos WHERE id = %s", (pedido_id,))
    detalles = fetch_all(
        """SELECT id, producto_id, cantidad - cantidad_apartada AS pendiente
           FROM pedido_detalles
           WHERE pedido_id = %s AND cantidad > cantidad_apartada""",
        (pedido_id,),
    )
    for detalle in detalles:
        apartar_linea(detalle["id"], detalle["producto_id"], int(detalle["pendiente"]), pedido["folio"])


def liberar_pedido(pedido_id):
    pedido = fetch_one("SELECT folio FROM pedidos WHERE id = %s", (pedido_id,))
    detalles = fetch_all(
        "SELECT id, producto_id, cantidad_apartada FROM pedido_detalles WHERE pedido_id = %s AND cantidad_apartada > 0",
        (pedido_id,),
    )
    for detalle in detalles:
        registrar_movimiento(
            detalle["producto_id"], "entrada", detalle["cantidad_apartada"], f"Apartado liberado pedido {pedido['folio']}"
        )
        execute("UPDATE pedido_detalles SET cantidad_apartada = 0 WHERE id = %s", (detalle["id"],))
    return list({detalle["producto_id"] for detalle in detalles})


def asignar_pendientes(producto_id):
    pendientes = fetch_all(
        """SELECT d.id, d.pedido_id, p.folio, d.cantidad - d.cantidad_apartada AS pendiente
           FROM pedido_detalles d
           JOIN pedidos p ON p.id = d.pedido_id
           WHERE d.producto_id = %s AND d.cantidad > d.cantidad_apartada
           ORDER BY p.id, d.id""",
        (producto_id,),
    )
    afectados = set()
    for fila in pendientes:
        tomado = apartar_linea(fila["id"], producto_id, int(fila["pendiente"]), fila["folio"])
        if tomado == 0:
            break
        afectados.add(fila["pedido_id"])
    for pedido_id in afectados:
        sincronizar_estado_pedido(pedido_id)


def evaluar_disponibilidad(lineas):
    por_producto = {}
    for linea in lineas:
        por_producto[linea["producto_id"]] = por_producto.get(linea["producto_id"], 0) + linea["cantidad"]

    avisos = []
    for producto_id, cantidad in por_producto.items():
        producto = fetch_one("SELECT nombre, stock, stock_minimo FROM productos WHERE id = %s", (producto_id,))
        stock = int(producto["stock"])
        faltante = max(cantidad - stock, 0)
        if faltante > 0:
            avisos.append({
                "producto_id": producto_id,
                "producto": producto["nombre"],
                "tipo": "fabricacion",
                "faltante": faltante,
                "mensaje": (
                    f"{producto['nombre']}: hay {stock} en existencia y se fabricarán {faltante} pieza(s) más. "
                    "Tu entrega tardará más de lo normal."
                ),
            })
        elif stock - cantidad < int(producto["stock_minimo"]):
            avisos.append({
                "producto_id": producto_id,
                "producto": producto["nombre"],
                "tipo": "stock_minimo",
                "faltante": 0,
                "mensaje": (
                    f"{producto['nombre']}: tu pedido deja el inventario por debajo del mínimo, "
                    "por lo que se producirán más piezas y tu entrega podría tardar más."
                ),
            })
    return avisos
