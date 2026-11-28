from datetime import date


def inicio_y_fin_mes(anio, mes):
    inicio = date(anio, mes, 1)
    if mes == 12:
        fin = date(anio + 1, 1, 1)
    else:
        fin = date(anio, mes + 1, 1)
    return inicio, fin


def ultimos_meses(cantidad):
    hoy = date.today()
    anio, mes = hoy.year, hoy.month
    meses = []
    for _ in range(cantidad):
        meses.append((anio, mes))
        mes -= 1
        if mes == 0:
            mes = 12
            anio -= 1
    return list(reversed(meses))
