from app.db import fetch_all, fetch_one, execute, execute_filas
from app.services.errores import ErrorInventario
from app.services.restos_service import (
    numero, planear_corte, piezas_de_materia, restos_disponibles, aplicar_plan,
    deshacer_orden, guardar_resto,
)


def registrar_movimiento_materia(materia_id, tipo, cantidad, motivo):
    if cantidad < 0:
        raise ErrorInventario("La cantidad no puede ser negativa")
    if tipo == "salida":
        # La resta solo se aplica si alcanza; así la existencia nunca queda negativa.
        filas = execute_filas(
            "UPDATE materias_primas SET existencia = existencia - %s WHERE id = %s AND existencia >= %s",
            (cantidad, materia_id, cantidad),
        )
        if not filas:
            materia = fetch_one("SELECT nombre, existencia FROM materias_primas WHERE id = %s", (materia_id,))
            nombre = materia["nombre"] if materia else f"materia {materia_id}"
            raise ErrorInventario(f"Existencia insuficiente de {nombre}")
    else:
        execute("UPDATE materias_primas SET existencia = existencia + %s WHERE id = %s", (cantidad, materia_id))
    execute(
        "INSERT INTO movimientos_materia_prima (materia_id, tipo, cantidad, motivo) VALUES (%s, %s, %s, %s)",
        (materia_id, tipo, cantidad, motivo),
    )


def lineas_de_receta(producto_id, piezas):
    return fetch_all(
        """SELECT pm.materia_id, mp.nombre, mp.existencia,
                  mp.largo_cm AS tabla_largo, mp.ancho_cm AS tabla_ancho,
                  pm.largo_cm AS pieza_largo, pm.ancho_cm AS pieza_ancho, pm.piezas AS piezas_por_mueble,
                  pm.cantidad * %s AS requerido
           FROM producto_materiales pm
           JOIN materias_primas mp ON mp.id = pm.materia_id
           WHERE pm.producto_id = %s
           ORDER BY pm.materia_id
           FOR UPDATE""",
        (piezas, producto_id),
    )


def es_medida(linea):
    return linea["pieza_largo"] is not None and linea["tabla_largo"] is not None


def planear_linea(linea, muebles):
    tabla = (float(linea["tabla_largo"]), numero(linea["tabla_ancho"]))
    pieza = (float(linea["pieza_largo"]), numero(linea["pieza_ancho"]))
    return planear_corte(
        tabla, pieza, muebles * int(linea["piezas_por_mueble"]),
        restos_disponibles(linea["materia_id"]),
        piezas_de_materia(linea["materia_id"]),
    )


def planear_consumo(producto_id, piezas):
    """Confirma que alcanza la materia prima para fabricar `piezas` muebles.

    Debe llamarse dentro de transaccion(): bloquea las materias y sus restos hasta
    que se consuma. Devuelve (planes, error); si hay error no se debe consumir nada.
    """
    lineas = lineas_de_receta(producto_id, piezas)
    if not lineas:
        return None, "El producto no tiene lista de materiales"

    planes = []
    faltantes = []
    for linea in lineas:
        if es_medida(linea):
            plan, error = planear_linea(linea, piezas)
            if error:
                return None, f"{linea['nombre']}: {error}"
            if plan["tablas"] > int(linea["existencia"]):
                faltantes.append(f"{linea['nombre']} (se necesitan {plan['tablas']} y hay {int(linea['existencia'])})")
            planes.append((linea, plan))
        else:
            if linea["existencia"] < linea["requerido"]:
                faltantes.append(
                    f"{linea['nombre']} (se necesitan {float(linea['requerido']):g} y hay {float(linea['existencia']):g})"
                )
            planes.append((linea, None))
    if faltantes:
        return None, "Falta materia prima: " + ", ".join(faltantes)
    return planes, None


def consumir_para_orden(orden_id, planes):
    """Descuenta la materia prima de los planes ya confirmados por planear_consumo."""
    for linea, plan in planes:
        if plan is not None:
            execute(
                "INSERT INTO ordenes_materiales (orden_id, materia_id, cantidad, medido, tablas) VALUES (%s, %s, %s, 1, %s)",
                (orden_id, linea["materia_id"], linea["requerido"], plan["tablas"]),
            )
            if plan["tablas"]:
                registrar_movimiento_materia(
                    linea["materia_id"], "salida", plan["tablas"],
                    f"Orden de producción {orden_id}: {plan['tablas']} unidad(es) completa(s)",
                )
            aplicar_plan(orden_id, linea["materia_id"], plan)
        else:
            execute(
                "INSERT INTO ordenes_materiales (orden_id, materia_id, cantidad) VALUES (%s, %s, %s)",
                (orden_id, linea["materia_id"], linea["requerido"]),
            )
            registrar_movimiento_materia(
                linea["materia_id"], "salida", linea["requerido"], f"Orden de producción {orden_id}"
            )


def restaurar_consumo(orden_id):
    bloqueado = fetch_one(
        "SELECT id FROM restos WHERE origen_orden_id = %s AND estado <> 'disponible' LIMIT 1", (orden_id,)
    )
    if bloqueado:
        return "Los sobrantes de esta orden ya se usaron o se descartaron; no se puede regresar la materia prima"

    consumos = fetch_all(
        """SELECT om.materia_id, om.cantidad, om.medido, om.tablas, mp.largo_cm, mp.ancho_cm
           FROM ordenes_materiales om JOIN materias_primas mp ON mp.id = om.materia_id
           WHERE om.orden_id = %s""",
        (orden_id,),
    )
    for consumo in consumos:
        motivo = f"Orden de producción {orden_id} eliminada"
        if consumo["medido"]:
            if consumo["tablas"]:
                registrar_movimiento_materia(consumo["materia_id"], "entrada", consumo["tablas"], motivo)
        elif consumo["largo_cm"] is not None:
            cantidad = float(consumo["cantidad"])
            enteras = int(cantidad)
            fraccion = cantidad - enteras
            if enteras:
                registrar_movimiento_materia(consumo["materia_id"], "entrada", enteras, motivo)
            if round(float(consumo["largo_cm"]) * fraccion, 2) > 0:
                guardar_resto(
                    consumo["materia_id"], round(float(consumo["largo_cm"]) * fraccion, 2),
                    numero(consumo["ancho_cm"]), None, motivo,
                )
        else:
            registrar_movimiento_materia(consumo["materia_id"], "entrada", consumo["cantidad"], motivo)

    deshacer_orden(orden_id)
    execute("DELETE FROM ordenes_materiales WHERE orden_id = %s", (orden_id,))
    return None
