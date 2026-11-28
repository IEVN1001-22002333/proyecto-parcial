from flask import Flask
from flask_cors import CORS
from app.utils.json_provider import JsonProvider
from app.routes.health import health_bp
from app.routes.auth import auth_bp
from app.routes.usuarios import usuarios_bp
from app.routes.clientes import clientes_bp
from app.routes.catalogo import catalogo_bp
from app.routes.pedidos import pedidos_bp
from app.routes.inventario import inventario_bp
from app.routes.produccion import produccion_bp
from app.routes.empleados import empleados_bp
from app.routes.ventas import ventas_bp
from app.routes.proveedores import proveedores_bp
from app.routes.entregas import entregas_bp
from app.routes.dashboard import dashboard_bp
from app.routes.tienda import tienda_bp
from app.routes.materias import materias_bp
from app.routes.restos import restos_bp


def create_app():
    app = Flask(__name__)
    app.json = JsonProvider(app)
    app.config["MAX_CONTENT_LENGTH"] = 3 * 1024 * 1024
    CORS(app, resources={r"/api/*": {"origins": "*"}})

    for bp in (
        health_bp, auth_bp, usuarios_bp, clientes_bp, catalogo_bp, pedidos_bp,
        inventario_bp, produccion_bp, empleados_bp, ventas_bp, proveedores_bp,
        entregas_bp, dashboard_bp, tienda_bp, materias_bp, restos_bp,
    ):
        app.register_blueprint(bp, url_prefix="/api")

    return app