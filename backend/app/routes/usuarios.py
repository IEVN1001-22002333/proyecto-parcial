from flask import Blueprint, request, jsonify, g
from werkzeug.security import generate_password_hash
from app.db import fetch_all, fetch_one, execute
from app.utils.auth import admin_required
from app.utils.crud import combinar, actualizar, formatear, obligatorio_faltante, limpiar
from app.services.clientes_service import asegurar_cliente, sincronizar_cliente

usuarios_bp = Blueprint("usuarios", __name__)

COLUMNAS = "id, nombre, correo, rol, activo, creado_en"
CAMPOS_EDITABLES = ["nombre", "correo", "rol", "activo"]
ROLES = ("admin", "cliente")


@usuarios_bp.route("/usuarios", methods=["GET"])
@admin_required
def listar_usuarios():
    usuarios = fetch_all(f"SELECT {COLUMNAS} FROM usuarios ORDER BY id")
    return jsonify([formatear(u) for u in usuarios])


@usuarios_bp.route("/usuarios/<int:usuario_id>", methods=["GET"])
@admin_required
def obtener_usuario(usuario_id):
    usuario = fetch_one(f"SELECT {COLUMNAS} FROM usuarios WHERE id = %s", (usuario_id,))
    if not usuario:
        return jsonify({"error": "Usuario no encontrado"}), 404
    return jsonify(formatear(usuario))


@usuarios_bp.route("/usuarios", methods=["POST"])
@admin_required
def crear_usuario():
    data = request.get_json() or {}
    nombre = (data.get("nombre") or "").strip()
    correo = (data.get("correo") or "").strip()
    password = data.get("password") or ""
    rol = data.get("rol") or "cliente"
    ciudad = limpiar(data.get("ciudad"))

    if not nombre or not correo or not password:
        return jsonify({"error": "Nombre, correo y contraseña son obligatorios"}), 400
    if rol not in ROLES:
        return jsonify({"error": "Rol inválido"}), 400
    if fetch_one("SELECT id FROM usuarios WHERE correo = %s", (correo,)):
        return jsonify({"error": "El correo ya está registrado"}), 409

    nuevo_id = execute(
        "INSERT INTO usuarios (nombre, correo, password_hash, rol) VALUES (%s, %s, %s, %s)",
        (nombre, correo, generate_password_hash(password), rol),
    )
    if rol == "cliente":
        asegurar_cliente(nuevo_id, ciudad)
    return jsonify({"id": nuevo_id, "nombre": nombre, "correo": correo, "rol": rol}), 201


@usuarios_bp.route("/usuarios/<int:usuario_id>", methods=["PUT"])
@admin_required
def actualizar_usuario(usuario_id):
    usuario = fetch_one(f"SELECT {COLUMNAS} FROM usuarios WHERE id = %s", (usuario_id,))
    if not usuario:
        return jsonify({"error": "Usuario no encontrado"}), 404

    data = request.get_json() or {}
    valores = combinar(usuario, data, CAMPOS_EDITABLES)

    falta = obligatorio_faltante(valores, {"nombre": "El nombre", "correo": "El correo"})
    if falta:
        return jsonify({"error": falta}), 400
    if valores["rol"] not in ROLES:
        return jsonify({"error": "Rol inválido"}), 400
    if valores["correo"] != usuario["correo"] and fetch_one("SELECT id FROM usuarios WHERE correo = %s", (valores["correo"],)):
        return jsonify({"error": "El correo ya está registrado"}), 409

    if data.get("password"):
        valores["password_hash"] = generate_password_hash(data["password"])

    actualizar("usuarios", usuario_id, valores)
    if valores["rol"] == "cliente":
        asegurar_cliente(usuario_id)
        sincronizar_cliente(usuario_id, valores["nombre"], valores["correo"])
    return jsonify({"mensaje": "Usuario actualizado"})


@usuarios_bp.route("/usuarios/<int:usuario_id>", methods=["DELETE"])
@admin_required
def eliminar_usuario(usuario_id):
    if usuario_id == g.usuario_id:
        return jsonify({"error": "No puedes eliminar tu propio usuario"}), 400
    if not fetch_one("SELECT id FROM usuarios WHERE id = %s", (usuario_id,)):
        return jsonify({"error": "Usuario no encontrado"}), 404
    execute("DELETE FROM usuarios WHERE id = %s", (usuario_id,))
    return jsonify({"mensaje": "Usuario eliminado"})
