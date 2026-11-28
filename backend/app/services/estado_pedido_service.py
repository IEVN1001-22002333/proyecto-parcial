from app.db import fetch_one, execute

ESTADOS_CALCULADOS = ("pendiente", "en_produccion", "pagado")


def faltante_de_pedido(pedido_id):
    fila = fetch_one(
        "SELECT COALESCE(SUM(cantidad - cantidad_apartada), 0) AS total FROM pedido_detalles WHERE pedido_id = %s",
        (pedido_id,),
    )
    return int(fila["total"])


def cobrado_de_pedido(pedido_id):
    fila = fetch_one(
        "SELECT COALESCE(SUM(monto), 0) AS total FROM pagos WHERE pedido_id = %s AND estado = 'confirmado'",
        (pedido_id,),
    )
    return float(fila["total"])


def saldo_de_pedido(pedido_id):
    pedido = fetch_one("SELECT total FROM pedidos WHERE id = %s", (pedido_id,))
    return round(float(pedido["total"]) - cobrado_de_pedido(pedido_id), 2)


def sincronizar_estado_pedido(pedido_id):
    pedido = fetch_one("SELECT total, estado FROM pedidos WHERE id = %s", (pedido_id,))
    if not pedido or pedido["estado"] not in ESTADOS_CALCULADOS:
        return

    cobrado = cobrado_de_pedido(pedido_id)

    if faltante_de_pedido(pedido_id) > 0:
        nuevo = "en_produccion"
    elif float(cobrado) >= float(pedido["total"]):
        nuevo = "pagado"
    else:
        nuevo = "pendiente"

    if nuevo != pedido["estado"]:
        execute("UPDATE pedidos SET estado = %s WHERE id = %s", (nuevo, pedido_id))
