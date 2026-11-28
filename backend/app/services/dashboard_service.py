from app.db import fetch_all, fetch_one
from app.utils.fechas import inicio_y_fin_mes, ultimos_meses
from app.services.pedidos_service import ventas_entre, ESTADOS_PEDIDO
from app.services.produccion_service import piezas_por_fabricar

ETAPAS = ("por_iniciar", "en_proceso", "terminado")
METODOS = ("tarjeta", "transferencia", "efectivo")


def numero(valor):
    return float(valor or 0)


def completar(filas, clave, valores, campos):
    por_clave = {fila[clave]: fila for fila in filas}
    resultado = []
    for valor in valores:
        fila = por_clave.get(valor)
        item = {clave: valor}
        for campo in campos:
            item[campo] = numero(fila[campo]) if fila else 0
        resultado.append(item)
    return resultado


def ventas_por_mes(cantidad=6):
    meses = []
    for anio, mes in ultimos_meses(cantidad):
        inicio, fin = inicio_y_fin_mes(anio, mes)
        pedidos = fetch_one(
            "SELECT COUNT(*) AS total FROM pedidos WHERE fecha_pedido >= %s AND fecha_pedido < %s",
            (inicio, fin),
        )["total"]
        meses.append({"mes": f"{anio}-{mes:02d}", "ventas": ventas_entre(inicio, fin), "pedidos": int(pedidos)})
    return meses


def pedidos_por_estado():
    filas = fetch_all("SELECT estado, COUNT(*) AS cantidad FROM pedidos GROUP BY estado")
    return completar(filas, "estado", ESTADOS_PEDIDO, ["cantidad"])


def ventas_por_producto():
    filas = fetch_all(
        """SELECT pr.nombre AS producto, SUM(d.cantidad) AS unidades,
                  SUM(d.cantidad * d.precio_unitario) AS ingresos
           FROM pedido_detalles d
           JOIN productos pr ON pr.id = d.producto_id
           GROUP BY pr.id, pr.nombre
           ORDER BY ingresos DESC"""
    )
    return [{"producto": f["producto"], "unidades": int(f["unidades"]), "ingresos": numero(f["ingresos"])} for f in filas]



def ventas_por_ciudad():
    filas = fetch_all(
        """SELECT COALESCE(NULLIF(c.ciudad, ''), 'Sin ciudad') AS ciudad, COUNT(*) AS pedidos, SUM(p.total) AS ingresos
           FROM pedidos p
           JOIN clientes c ON c.id = p.cliente_id
           GROUP BY ciudad
           ORDER BY ingresos DESC
           LIMIT 6"""
    )
    return [{"ciudad": f["ciudad"], "pedidos": int(f["pedidos"]), "ingresos": numero(f["ingresos"])} for f in filas]


def metodos_pago():
    filas = fetch_all(
        "SELECT metodo, SUM(monto) AS monto FROM pagos WHERE estado = 'confirmado' GROUP BY metodo"
    )
    return completar(filas, "metodo", METODOS, ["monto"])


def cobranza_mes(inicio, fin):
    ventas = ventas_entre(inicio, fin)
    cobrado = numero(fetch_one(
        "SELECT COALESCE(SUM(monto), 0) AS total FROM pagos WHERE estado = 'confirmado' AND fecha >= %s AND fecha < %s",
        (inicio, fin),
    )["total"])
    return {"cobrado": cobrado, "pendiente": round(max(ventas - cobrado, 0), 2)}


def ticket_promedio():
    fila = fetch_one("SELECT COALESCE(AVG(total), 0) AS promedio FROM pedidos")
    return round(numero(fila["promedio"]), 2)


def inventario():
    filas = fetch_all("SELECT nombre, stock, stock_minimo FROM productos WHERE activo = 1 ORDER BY (stock < stock_minimo) DESC, stock ASC, nombre")
    return [{"producto": f["nombre"], "stock": int(f["stock"]), "stock_minimo": int(f["stock_minimo"])} for f in filas]


def inventario_materias():
    filas = fetch_all(
        """SELECT nombre, unidad, existencia, stock_minimo
           FROM materias_primas
           WHERE activo = 1
           ORDER BY (existencia < stock_minimo) DESC, (stock_minimo - existencia) DESC, nombre
           LIMIT 10"""
    )
    return [
        {"nombre": f["nombre"], "unidad": f["unidad"], "existencia": numero(f["existencia"]), "stock_minimo": numero(f["stock_minimo"])}
        for f in filas
    ]


def por_fabricar():
    return piezas_por_fabricar()


def materias_bajo_minimo():
    filas = fetch_all(
        """SELECT nombre, unidad, existencia, stock_minimo
           FROM materias_primas
           WHERE activo = 1 AND existencia < stock_minimo
           ORDER BY (stock_minimo - existencia) DESC
           LIMIT 5"""
    )
    return [
        {"nombre": f["nombre"], "unidad": f["unidad"], "existencia": numero(f["existencia"]), "stock_minimo": numero(f["stock_minimo"])}
        for f in filas
    ]


def produccion_por_etapa():
    filas = fetch_all(
        "SELECT etapa, COUNT(*) AS ordenes, COALESCE(SUM(piezas), 0) AS piezas FROM ordenes_produccion GROUP BY etapa"
    )
    return completar(filas, "etapa", ETAPAS, ["ordenes", "piezas"])


def carga_empleados():
    filas = fetch_all(
        """SELECT e.nombre AS empleado, COUNT(*) AS ordenes
           FROM orden_empleados oe
           JOIN empleados e ON e.id = oe.empleado_id
           JOIN ordenes_produccion o ON o.id = oe.orden_id AND o.etapa <> 'terminado'
           GROUP BY e.id, e.nombre
           ORDER BY ordenes DESC, e.nombre
           LIMIT 8"""
    )
    sin_personal = fetch_one(
        """SELECT COUNT(*) AS total FROM ordenes_produccion o
           WHERE o.etapa <> 'terminado'
             AND NOT EXISTS (SELECT 1 FROM orden_empleados oe WHERE oe.orden_id = o.id)"""
    )["total"]
    return {
        "empleados": [{"empleado": f["empleado"], "ordenes": int(f["ordenes"])} for f in filas],
        "ordenes_sin_personal": int(sin_personal),
    }


def calificaciones():
    filas = fetch_all(
        "SELECT calificacion, COUNT(*) AS cantidad FROM entregas WHERE calificacion IS NOT NULL GROUP BY calificacion"
    )
    return completar(filas, "calificacion", (1, 2, 3, 4, 5), ["cantidad"])


def calificacion_por_producto():
    filas = fetch_all(
        """SELECT pr.nombre AS producto, ROUND(AVG(e.calificacion), 2) AS promedio, COUNT(*) AS resenas
           FROM entregas e
           JOIN (SELECT DISTINCT pedido_id, producto_id FROM pedido_detalles) d ON d.pedido_id = e.pedido_id
           JOIN productos pr ON pr.id = d.producto_id
           WHERE e.calificacion IS NOT NULL
           GROUP BY pr.id, pr.nombre
           ORDER BY promedio DESC"""
    )
    return [{"producto": f["producto"], "promedio": numero(f["promedio"]), "resenas": int(f["resenas"])} for f in filas]


def tendencia_mercadeo(dias=30):
    filas = fetch_all(
        "SELECT fecha, visitas, seguidores, gasto_publicidad FROM metricas_mercadeo ORDER BY fecha DESC LIMIT %s",
        (dias,),
    )
    return [
        {
            "fecha": f["fecha"].isoformat(),
            "visitas": int(f["visitas"]),
            "seguidores": int(f["seguidores"]),
            "gasto": numero(f["gasto_publicidad"]),
        }
        for f in reversed(filas)
    ]


def clientes_registrados():
    return int(fetch_one("SELECT COUNT(*) AS total FROM clientes WHERE usuario_id IS NOT NULL")["total"])


def ingresos_totales():
    return numero(fetch_one("SELECT COALESCE(SUM(total), 0) AS total FROM pedidos")["total"])


def total_pedidos():
    return int(fetch_one("SELECT COUNT(*) AS total FROM pedidos")["total"])
