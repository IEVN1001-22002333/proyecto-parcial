from app.db import fetch_all


def piezas_por_fabricar():
    filas = fetch_all(
        """SELECT pr.id AS producto_id, pr.nombre AS producto, pr.stock, pr.stock_minimo,
                  COALESCE((SELECT SUM(d.cantidad - d.cantidad_apartada)
                            FROM pedido_detalles d
                            WHERE d.producto_id = pr.id AND d.cantidad > d.cantidad_apartada), 0) AS para_pedidos,
                  COALESCE((SELECT SUM(o.piezas)
                            FROM ordenes_produccion o
                            WHERE o.producto_id = pr.id AND o.etapa <> 'terminado'), 0) AS en_fabricacion
           FROM productos pr
           WHERE pr.activo = 1
           ORDER BY pr.nombre"""
    )
    resultado = []
    for fila in filas:
        stock = int(fila["stock"])
        minimo = int(fila["stock_minimo"])
        para_pedidos = int(fila["para_pedidos"])
        para_minimo = max(minimo - stock, 0)
        en_fabricacion = int(fila["en_fabricacion"])
        por_fabricar = max(para_pedidos + para_minimo - en_fabricacion, 0)
        if por_fabricar > 0:
            resultado.append({
                "producto_id": fila["producto_id"],
                "producto": fila["producto"],
                "stock": stock,
                "stock_minimo": minimo,
                "para_pedidos": para_pedidos,
                "para_minimo": para_minimo,
                "en_fabricacion": en_fabricacion,
                "por_fabricar": por_fabricar,
            })
    return resultado
