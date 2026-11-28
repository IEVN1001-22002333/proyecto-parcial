from getpass import getpass
from werkzeug.security import generate_password_hash
from app.db import fetch_one, execute


def main():
    nombre = input("Nombre del administrador: ").strip()
    correo = input("Correo: ").strip()
    password = getpass("Contraseña: ")

    if fetch_one("SELECT id FROM usuarios WHERE correo = %s", (correo,)):
        print("Ya existe un usuario con ese correo")
        return

    execute(
        "INSERT INTO usuarios (nombre, correo, password_hash, rol) VALUES (%s, %s, %s, 'admin')",
        (nombre, correo, generate_password_hash(password)),
    )
    print("Administrador creado")


if __name__ == "__main__":
    main()
