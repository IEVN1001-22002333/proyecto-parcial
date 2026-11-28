from app.db import execute, fetch_all

PREFIJOS = {
    "materias_primas": "MP",
    "productos": "MU",
}


def asignar_sku(tabla, registro_id):
    prefijo = PREFIJOS[tabla]
    usados = {
        fila["sku"]
        for fila in fetch_all(
            f"SELECT sku FROM {tabla} WHERE sku IS NOT NULL AND id <> %s", (registro_id,)
        )
    }
    numero = registro_id
    sku = f"{prefijo}-{numero:03d}"
    while sku in usados:
        numero += 1
        sku = f"{prefijo}-{numero:03d}"
    execute(f"UPDATE {tabla} SET sku = %s WHERE id = %s", (sku, registro_id))
    return sku