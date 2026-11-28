from app.db import fetch_one, execute


def registrar_movimiento(producto_id, tipo, cantidad, motivo):
    producto = fetch_one("SELECT id, stock FROM productos WHERE id = %s", (producto_id,))
    if not producto:
        return "Producto no encontrado"
    if tipo == "salida" and producto["stock"] < cantidad:
        return "Stock insuficiente"
    delta = cantidad if tipo == "entrada" else -cantidad
    execute("UPDATE productos SET stock = stock + %s WHERE id = %s", (delta, producto_id))
    execute(
        "INSERT INTO movimientos_inventario (producto_id, tipo, cantidad, motivo) VALUES (%s, %s, %s, %s)",
        (producto_id, tipo, cantidad, motivo),
    )
    return None
