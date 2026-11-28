from app.db import execute

BOOLEANOS = ("activo", "armado_opcional", "dano_traslado")


def limpiar(valor):
    if isinstance(valor, str):
        valor = valor.strip()
        return valor or None
    return valor


def combinar(actual, data, campos):
    valores = {}
    for campo in campos:
        valor = limpiar(data[campo]) if campo in data else actual[campo]
        if campo in BOOLEANOS:
            valor = int(bool(valor))
        valores[campo] = valor
    return valores


def obligatorio_faltante(valores, obligatorios):
    for campo, etiqueta in obligatorios.items():
        if valores.get(campo) in (None, ""):
            return f"{etiqueta} es obligatorio"
    return None


def actualizar(tabla, registro_id, valores):
    columnas = ", ".join(f"{columna} = %s" for columna in valores)
    execute(f"UPDATE {tabla} SET {columnas} WHERE id = %s", (*valores.values(), registro_id))


def formatear(registro):
    if registro is None:
        return None
    for campo in BOOLEANOS:
        if campo in registro and registro[campo] is not None:
            registro[campo] = bool(registro[campo])
    return registro
