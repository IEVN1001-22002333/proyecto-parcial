from app.db import fetch_all


def indicadores_entregas():
    filas = fetch_all("""
SELECT e.calificacion, e.dano_traslado, e.estado, e.fecha_entrega, p.fecha_entrega AS fecha_prometida
FROM entregas e
JOIN pedidos p ON p.id = e.pedido_id
""")
    calificaciones = [f["calificacion"] for f in filas if f["calificacion"] is not None]
    entregadas = [f for f in filas if f["estado"] == "entregado"]
    sin_dano = [f for f in entregadas if not f["dano_traslado"]]
    con_fecha_prometida = [f for f in entregadas if f["fecha_entrega"] and f["fecha_prometida"]]
    a_tiempo = [f for f in con_fecha_prometida if f["fecha_entrega"] <= f["fecha_prometida"]]

    def porcentaje(parte, total):
        return round(len(parte) / len(total) * 100, 1) if total else 0

    return {
        "calificacion_promedio": round(sum(calificaciones) / len(calificaciones), 2) if calificaciones else 0,
        "entregas_sin_dano_pct": porcentaje(sin_dano, entregadas),
        "entregas_a_tiempo_pct": porcentaje(a_tiempo, con_fecha_prometida),
    }
