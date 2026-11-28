from app.db import fetch_one, execute


def asegurar_cliente(usuario_id, ciudad=None):
    existente = fetch_one("SELECT id FROM clientes WHERE usuario_id = %s", (usuario_id,))
    if existente:
        return existente["id"]
    usuario = fetch_one("SELECT nombre, correo FROM usuarios WHERE id = %s", (usuario_id,))
    if not usuario:
        return None
    return execute(
        "INSERT INTO clientes (usuario_id, nombre, correo, ciudad) VALUES (%s, %s, %s, %s)",
        (usuario_id, usuario["nombre"], usuario["correo"], ciudad),
    )


def sincronizar_cliente(usuario_id, nombre, correo):
    execute(
        "UPDATE clientes SET nombre = %s, correo = %s WHERE usuario_id = %s",
        (nombre, correo, usuario_id),
    )
