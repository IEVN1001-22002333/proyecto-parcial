from datetime import datetime, timedelta, timezone
import jwt
from flask import Blueprint, request, jsonify
from werkzeug.security import check_password_hash, generate_password_hash
from app.config import Config
from app.db import fetch_one, execute

auth_bp = Blueprint("auth", __name__)


def generar_token(usuario):
    ahora = datetime.now(timezone.utc)
    return jwt.encode(
        {
            "sub": str(usuario["id"]),
            "rol": usuario["rol"],
            "iat": ahora,
            "exp": ahora + timedelta(hours=Config.JWT_HOURS),
        },
        Config.JWT_SECRET,
        algorithm="HS256",
    )


@auth_bp.route("/auth/login", methods=["POST"])
def login():
    data = request.get_json() or {}
    correo = (data.get("correo") or "").strip()
    password = data.get("password") or ""

    if not correo or not password:
        return jsonify({"error": "Correo y contraseña son obligatorios"}), 400

    usuario = fetch_one(
        "SELECT id, nombre, correo, rol, password_hash, activo FROM usuarios WHERE correo = %s",
        (correo,),
    )
    if not usuario or not usuario["activo"]:
        return jsonify({"error": "Credenciales incorrectas"}), 401
    if not check_password_hash(usuario["password_hash"], password):
        return jsonify({"error": "Credenciales incorrectas"}), 401

    return jsonify({
        "token": generar_token(usuario),
        "usuario": {
            "id": usuario["id"],
            "nombre": usuario["nombre"],
            "correo": usuario["correo"],
            "rol": usuario["rol"],
        },
    })


@auth_bp.route("/auth/registro", methods=["POST"])
def registro():
    data = request.get_json() or {}
    nombre = (data.get("nombre") or "").strip()
    correo = (data.get("correo") or "").strip()
    password = data.get("password") or ""
    ciudad = (data.get("ciudad") or "").strip() or None

    if not nombre or not correo or not password:
        return jsonify({"error": "Nombre, correo y contraseña son obligatorios"}), 400
    if not ciudad:
        return jsonify({"error": "La ciudad es obligatoria"}), 400
    if len(ciudad) > 100:
        return jsonify({"error": "La ciudad no puede superar los 100 caracteres"}), 400
    if len(password) < 6:
        return jsonify({"error": "La contraseña debe tener al menos 6 caracteres"}), 400
    if fetch_one("SELECT id FROM usuarios WHERE correo = %s", (correo,)):
        return jsonify({"error": "El correo ya está registrado"}), 409

    usuario_id = execute(
        "INSERT INTO usuarios (nombre, correo, password_hash, rol) VALUES (%s, %s, %s, 'cliente')",
        (nombre, correo, generate_password_hash(password)),
    )
    execute(
        "INSERT INTO clientes (usuario_id, nombre, correo, ciudad) VALUES (%s, %s, %s, %s)",
        (usuario_id, nombre, correo, ciudad),
    )
    return jsonify({"mensaje": "Cuenta creada"}), 201
