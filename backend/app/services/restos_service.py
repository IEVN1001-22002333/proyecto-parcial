from app.db import fetch_all, execute, execute_filas, transaccion
from app.services.errores import ErrorInventario

TOLERANCIA = 0.001


def numero(valor):
    return None if valor is None else float(valor)


def cabe(pieza, hueco):
    if pieza[1] is None or hueco[1] is None:
        return pieza[0] <= hueco[0] + TOLERANCIA
    return pieza[0] <= hueco[0] + TOLERANCIA and pieza[1] <= hueco[1] + TOLERANCIA


def area(hueco):
    return hueco[0] * (hueco[1] if hueco[1] is not None else 1)


def sobrantes(hueco, pieza):
    if pieza[1] is None or hueco[1] is None:
        resto = round(hueco[0] - pieza[0], 2)
        return [(resto, None)] if resto > 0 else []
    largo_hueco, ancho_hueco = hueco
    largo, ancho = pieza
    resultado = []
    if round(largo_hueco - largo, 2) > 0:
        resultado.append((round(largo_hueco - largo, 2), ancho_hueco))
    if round(ancho_hueco - ancho, 2) > 0:
        resultado.append((largo, round(ancho_hueco - ancho, 2)))
    return resultado


def es_util(hueco, piezas):
    if not piezas:
        return True
    return any(cabe(pieza, hueco) for pieza in piezas)


def pieza_en_tabla(tabla, pieza):
    if cabe(pieza, tabla):
        return pieza
    if pieza[1] is not None and tabla[1] is not None and cabe((pieza[1], pieza[0]), tabla):
        return (pieza[1], pieza[0])
    return None


def piezas_de_materia(materia_id):
    filas = fetch_all(
        "SELECT DISTINCT largo_cm, ancho_cm FROM producto_materiales WHERE materia_id = %s AND largo_cm IS NOT NULL",
        (materia_id,),
    )
    return [(float(f["largo_cm"]), numero(f["ancho_cm"])) for f in filas]


def restos_disponibles(materia_id):
    filas = fetch_all(
        "SELECT id, largo_cm, ancho_cm FROM restos WHERE materia_id = %s AND estado = 'disponible' ORDER BY id FOR UPDATE",
        (materia_id,),
    )
    return [{"id": f["id"], "largo": float(f["largo_cm"]), "ancho": numero(f["ancho_cm"])} for f in filas]


def planear_corte(tabla, pieza, cantidad, restos, piezas_utiles):
    reserva = [dict(r) for r in restos]
    usados = []
    tablas = 0
    mermas = []

    for _ in range(cantidad):
        candidatos = [r for r in reserva if cabe(pieza, (r["largo"], r["ancho"]))]
        if candidatos:
            elegido = min(candidatos, key=lambda r: (area((r["largo"], r["ancho"])), r["id"] or 10**9))
            reserva.remove(elegido)
            if elegido["id"]:
                usados.append(elegido["id"])
            hueco = (elegido["largo"], elegido["ancho"])
            colocada = pieza
        else:
            colocada = pieza_en_tabla(tabla, pieza)
            if colocada is None:
                return None, "La pieza no cabe en la tabla de la materia prima"
            tablas += 1
            hueco = tabla

        for sobrante in sobrantes(hueco, colocada):
            if es_util(sobrante, piezas_utiles):
                reserva.append({"id": None, "largo": sobrante[0], "ancho": sobrante[1]})
            else:
                mermas.append(sobrante)

    nuevos = [(r["largo"], r["ancho"]) for r in reserva if r["id"] is None]
    return {"tablas": tablas, "usados": usados, "nuevos": nuevos, "mermas": mermas}, None


def guardar_resto(materia_id, largo, ancho, orden_id, origen):
    execute(
        "INSERT INTO restos (materia_id, largo_cm, ancho_cm, origen, origen_orden_id) VALUES (%s, %s, %s, %s, %s)",
        (materia_id, largo, ancho, origen, orden_id),
    )


def guardar_merma(materia_id, largo, ancho, motivo, orden_id=None, recuperable=True):
    execute(
        "INSERT INTO mermas (materia_id, largo_cm, ancho_cm, motivo, origen_orden_id, recuperable) VALUES (%s, %s, %s, %s, %s, %s)",
        (materia_id, largo, ancho, motivo, orden_id, int(bool(recuperable))),
    )


def aplicar_plan(orden_id, materia_id, plan):
    for resto_id in plan["usados"]:
        filas = execute_filas(
            "UPDATE restos SET estado = 'usado', usado_en_orden_id = %s WHERE id = %s AND estado = 'disponible'",
            (orden_id, resto_id),
        )
        if not filas:
            raise ErrorInventario("Un resto de materia prima ya fue usado por otra orden; vuelve a intentarlo")
    for largo, ancho in plan["nuevos"]:
        guardar_resto(materia_id, largo, ancho, orden_id, f"Orden #{orden_id}")
    for largo, ancho in plan["mermas"]:
        guardar_merma(materia_id, largo, ancho, f"Sobrante sin uso de la orden #{orden_id}", orden_id)


def deshacer_orden(orden_id):
    execute(
        "UPDATE restos SET estado = 'disponible', usado_en_orden_id = NULL WHERE usado_en_orden_id = %s",
        (orden_id,),
    )
    execute("DELETE FROM restos WHERE origen_orden_id = %s", (orden_id,))
    execute("DELETE FROM mermas WHERE origen_orden_id = %s", (orden_id,))


def recuperar_mermas(materia_ids=None):
    """Regresa a restos las mermas recuperables que ya caben en alguna pieza de receta.

    Se llama cuando cambia una receta (nueva pieza, otra medida) o a mano desde
    Inventario. Sin materia_ids revisa todas las materias. Devuelve cuántas recuperó.
    """
    sql = "SELECT id, materia_id, largo_cm, ancho_cm, origen_orden_id FROM mermas WHERE recuperable = 1"
    params = ()
    if materia_ids is not None:
        materia_ids = list(materia_ids)
        if not materia_ids:
            return 0
        sql += " AND materia_id IN (" + ", ".join(["%s"] * len(materia_ids)) + ")"
        params = tuple(materia_ids)

    recuperadas = 0
    with transaccion():
        piezas = {}
        for merma in fetch_all(sql + " ORDER BY id", params):
            materia_id = merma["materia_id"]
            if materia_id not in piezas:
                piezas[materia_id] = piezas_de_materia(materia_id)
            if not piezas[materia_id]:
                continue
            hueco = (float(merma["largo_cm"]), numero(merma["ancho_cm"]))
            if not es_util(hueco, piezas[materia_id]):
                continue
            execute(
                "INSERT INTO restos (materia_id, largo_cm, ancho_cm, origen, origen_orden_id) VALUES (%s, %s, %s, %s, %s)",
                (materia_id, merma["largo_cm"], merma["ancho_cm"], f"Recuperado de merma #{merma['id']}", merma["origen_orden_id"]),
            )
            execute("DELETE FROM mermas WHERE id = %s", (merma["id"],))
            recuperadas += 1
    return recuperadas
