from datetime import date
from flask import Blueprint, request, jsonify
from app.config import Config
from app.db import fetch_all, fetch_one, execute
from app.utils.auth import admin_required
from app.utils.fechas import inicio_y_fin_mes, ultimos_meses
from app.services.pedidos_service import ventas_entre
from app.services.entregas_service import indicadores_entregas
from app.services import dashboard_service as ds

dashboard_bp = Blueprint("dashboard", __name__)

ESTADOS_ACTIVOS = ("pendiente", "en_produccion", "pagado", "enviado")


def mercadeo():
    totales = fetch_one("SELECT COALESCE(SUM(visitas), 0) AS visitas, COALESCE(SUM(gasto_publicidad), 0) AS gasto FROM metricas_mercadeo")
    ultimo = fetch_one("SELECT seguidores FROM metricas_mercadeo ORDER BY fecha DESC LIMIT 1")
    pedidos = fetch_one("SELECT COUNT(*) AS total FROM pedidos")["total"]

    visitas = int(totales["visitas"])
    gasto = float(totales["gasto"])
    metas = Config.METAS
    return {
        "visitas": {"valor": visitas, "meta": metas["visitas"]},
        "conversion": {"valor": round(pedidos / visitas * 100, 2) if visitas else 0, "meta": metas["conversion"]},
        "cac": {"valor": round(gasto / pedidos, 2) if pedidos else 0, "meta": metas["cac"]},
        "seguidores": {"valor": ultimo["seguidores"] if ultimo else 0, "meta": metas["seguidores"]},
        "pedidos": {"valor": pedidos, "meta": metas["pedidos"]},
        "ingresos": {"valor": ds.ingresos_totales(), "meta": metas["ingresos"]},
        "clientes": {"valor": ds.clientes_registrados(), "meta": metas["clientes"]},
    }


@dashboard_bp.route("/dashboard", methods=["GET"])
@admin_required
def obtener_dashboard():
    hoy = date.today()
    inicio, fin = inicio_y_fin_mes(hoy.year, hoy.month)
    anio_anterior, mes_anterior = ultimos_meses(2)[0]
    inicio_anterior, fin_anterior = inicio_y_fin_mes(anio_anterior, mes_anterior)

    ingresos = ventas_entre(inicio, fin)
    anterior = ventas_entre(inicio_anterior, fin_anterior)
    variacion = round((ingresos - anterior) / anterior * 100, 1) if anterior else None

    activos = fetch_one(
        "SELECT COUNT(*) AS total FROM pedidos WHERE estado IN ('pendiente', 'en_produccion', 'pagado', 'enviado')"
    )["total"]
    entregas = indicadores_entregas()

    return jsonify({
        "ingresos_mes": ingresos,
        "ingresos_mes_anterior": anterior,
        "variacion_ingresos_pct": variacion,
        "pedidos_activos": activos,
        "ticket_promedio": {"valor": ds.ticket_promedio(), "meta": Config.METAS["ticket"]},
        "entregas_a_tiempo_pct": entregas["entregas_a_tiempo_pct"],
        "entregas_sin_dano_pct": entregas["entregas_sin_dano_pct"],
        "calificacion_promedio": entregas["calificacion_promedio"],
        "cobranza_mes": ds.cobranza_mes(inicio, fin),
        "ventas_por_mes": ds.ventas_por_mes(6),
        "pedidos_por_estado": ds.pedidos_por_estado(),
        "ventas_por_producto": ds.ventas_por_producto(),
        "ventas_por_ciudad": ds.ventas_por_ciudad(),
        "metodos_pago": ds.metodos_pago(),
        "inventario": ds.inventario(),
        "inventario_materias": ds.inventario_materias(),
        "por_fabricar": ds.por_fabricar(),
        "materias_bajo_minimo": ds.materias_bajo_minimo(),
        "produccion_por_etapa": ds.produccion_por_etapa(),
        "carga_empleados": ds.carga_empleados(),
        "calificaciones": ds.calificaciones(),
        "calificacion_por_producto": ds.calificacion_por_producto(),
        "tendencia_mercadeo": ds.tendencia_mercadeo(30),
        "mercadeo": mercadeo(),
    })


@dashboard_bp.route("/mercadeo/metricas", methods=["GET"])
@admin_required
def listar_metricas():
    metricas = fetch_all("SELECT id, fecha, visitas, seguidores, gasto_publicidad FROM metricas_mercadeo ORDER BY fecha DESC")
    return jsonify(metricas)


@dashboard_bp.route("/mercadeo/metricas", methods=["POST"])
@admin_required
def registrar_metricas():
    data = request.get_json() or {}
    try:
        visitas = int(data.get("visitas") or 0)
        seguidores = int(data.get("seguidores") or 0)
        gasto = float(data.get("gasto_publicidad") or 0)
    except (TypeError, ValueError):
        return jsonify({"error": "Visitas, seguidores y gasto deben ser números"}), 400

    execute(
        """INSERT INTO metricas_mercadeo (fecha, visitas, seguidores, gasto_publicidad)
           VALUES (%s, %s, %s, %s)
           ON DUPLICATE KEY UPDATE
             visitas = VALUES(visitas),
             seguidores = VALUES(seguidores),
             gasto_publicidad = VALUES(gasto_publicidad)""",
        (data.get("fecha") or date.today(), visitas, seguidores, gasto),
    )
    return jsonify({"mensaje": "Métricas guardadas"}), 201
