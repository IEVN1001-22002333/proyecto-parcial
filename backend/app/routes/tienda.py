from flask import Blueprint, request, jsonify, g
from app.db import fetch_all, fetch_one, execute
from app.config import Config
from app.utils.auth import token_required
from app.services.clientes_service import asegurar_cliente
from app.utils.crud import formatear
from app.services.pedidos_service import guardar_pedido, calcular_lineas
from app.services.reservas_service import evaluar_disponibilidad
from app.services.estado_pedido_service import faltante_de_pedido, sincronizar_estado_pedido

tienda_bp = Blueprint("tienda", __name__)

METODOS_PAGO = ("tarjeta", "efectivo")
CAMPOS_DIRECCION = (
    ("calle", "calle y número"),
    ("colonia", "colonia"),
    ("ciudad", "ciudad"),
    ("estado", "estado"),
    ("cp", "código postal"),
)
AVISO_FABRICACION = "Algunas piezas de tu pedido se están fabricando, por eso tu entrega tardará más de lo normal."


def armar_direccion(datos):
    datos = datos if isinstance(datos, dict) else {}
    limpio = {campo: str(datos.get(campo) or "").strip() for campo, _ in CAMPOS_DIRECCION}
    limpio["referencias"] = str(datos.get("referencias") or "").strip()
    for campo, nombre in CAMPOS_DIRECCION:
        if not limpio[campo]:
            return None, f"Escribe tu {nombre} para la entrega"
    if not (limpio["cp"].isdigit() and len(limpio["cp"]) == 5):
        return None, "El código postal debe tener 5 dígitos"
    texto = f"{limpio['calle']}, Col. {limpio['colonia']}, {limpio['ciudad']}, {limpio['estado']}, C.P. {limpio['cp']}"
    if limpio["referencias"]:
        texto += f". Referencias: {limpio['referencias']}"
    return texto[:300], None


def cliente_actual():
    if g.rol != "cliente":
        return None
    asegurar_cliente(g.usuario_id)
    return fetch_one("SELECT id, nombre FROM clientes WHERE usuario_id = %s", (g.usuario_id,))


@tienda_bp.route("/tienda/configuracion", methods=["GET"])
def configuracion_tienda():
    return jsonify({"costo_armado": Config.COSTO_ARMADO})


@tienda_bp.route("/tienda/productos", methods=["GET"])
def productos_tienda():
    productos = fetch_all(
        """SELECT id, sku, nombre, foto_url, descripcion, medidas, precio_base, stock > 0 AS disponible
           FROM productos WHERE activo = 1 ORDER BY nombre"""
    )
    for producto in productos:
        producto["disponible"] = bool(producto["disponible"])
    return jsonify(productos)


@tienda_bp.route("/tienda/productos/<int:producto_id>", methods=["GET"])
def detalle_producto_tienda(producto_id):
    producto = fetch_one(
        """SELECT id, sku, nombre, foto_url, descripcion, medidas, peso_kg,
                  carga_maxima, tiempo_armado_min, garantia_meses, precio_base, stock > 0 AS disponible
           FROM productos WHERE id = %s AND activo = 1""",
        (producto_id,),
    )
    if not producto:
        return jsonify({"error": "Producto no encontrado"}), 404
    producto["disponible"] = bool(producto["disponible"])
    return jsonify(producto)


@tienda_bp.route("/tienda/pedidos/verificar", methods=["POST"])
@token_required
def verificar_pedido():
    resumen, error = calcular_lineas((request.get_json() or {}).get("items") or [])
    if error:
        return jsonify({"error": error}), 400
    return jsonify({"avisos": evaluar_disponibilidad(resumen["lineas"])})


@tienda_bp.route("/tienda/pedidos", methods=["POST"])
@token_required
def comprar():
    cliente = cliente_actual()
    if not cliente:
        return jsonify({"error": "Esta cuenta no es de cliente"}), 403

    data = request.get_json() or {}
    metodo = data.get("metodo_pago")
    if metodo not in METODOS_PAGO:
        return jsonify({"error": "Elige un método de pago: tarjeta o efectivo en sucursal"}), 400

    direccion, error = armar_direccion(data.get("direccion"))
    if error:
        return jsonify({"error": error}), 400

    resultado, error = guardar_pedido(
        cliente["id"],
        data.get("armado_opcional"),
        data.get("fecha_entrega"),
        data.get("items") or [],
        direccion,
    )
    if error:
        return jsonify({"error": error}), 400

    total = fetch_one("SELECT total FROM pedidos WHERE id = %s", (resultado["id"],))["total"]
    estado_pago = "confirmado" if metodo == "tarjeta" else "pendiente"
    execute(
        "INSERT INTO pagos (pedido_id, monto, metodo, estado, fecha) VALUES (%s, %s, %s, %s, CURDATE())",
        (resultado["id"], total, metodo, estado_pago),
    )
    sincronizar_estado_pedido(resultado["id"])
    return jsonify(resultado), 201


@tienda_bp.route("/tienda/pedidos", methods=["GET"])
@token_required
def mis_pedidos():
    cliente = cliente_actual()
    if not cliente:
        return jsonify({"error": "Esta cuenta no es de cliente"}), 403
    pedidos = fetch_all(
        """SELECT p.id, p.folio, p.fecha_pedido, p.estado, p.total, e.calificacion
           FROM pedidos p
           LEFT JOIN entregas e ON e.pedido_id = p.id
           WHERE p.cliente_id = %s
           ORDER BY p.id DESC""",
        (cliente["id"],),
    )
    return jsonify(pedidos)


@tienda_bp.route("/tienda/pedidos/<int:pedido_id>", methods=["GET"])
@token_required
def detalle_pedido(pedido_id):
    cliente = cliente_actual()
    if not cliente:
        return jsonify({"error": "Esta cuenta no es de cliente"}), 403
    pedido = fetch_one(
        """SELECT id, folio, fecha_pedido, fecha_entrega, direccion_entrega, armado_opcional,
                  subtotal, descuento, costo_armado, total, estado
           FROM pedidos WHERE id = %s AND cliente_id = %s""",
        (pedido_id, cliente["id"]),
    )
    if not pedido:
        return jsonify({"error": "Pedido no encontrado"}), 404
    detalles = fetch_all(
        """SELECT pr.nombre AS producto, pr.foto_url, d.cantidad, d.precio_unitario
           FROM pedido_detalles d
           JOIN productos pr ON pr.id = d.producto_id
           WHERE d.pedido_id = %s""",
        (pedido_id,),
    )
    entrega = fetch_one(
        "SELECT estado, fecha_envio, fecha_entrega, calificacion FROM entregas WHERE pedido_id = %s",
        (pedido_id,),
    )
    pago = fetch_one(
        "SELECT metodo, estado FROM pagos WHERE pedido_id = %s ORDER BY id DESC LIMIT 1",
        (pedido_id,),
    )
    aviso = AVISO_FABRICACION if faltante_de_pedido(pedido_id) > 0 else None
    return jsonify({"pedido": formatear(pedido), "detalles": detalles, "entrega": entrega, "pago": pago, "aviso": aviso})


@tienda_bp.route("/tienda/pedidos/<int:pedido_id>/calificacion", methods=["POST"])
@token_required
def calificar_pedido(pedido_id):
    cliente = cliente_actual()
    if not cliente:
        return jsonify({"error": "Esta cuenta no es de cliente"}), 403
    pedido = fetch_one(
        "SELECT id, estado FROM pedidos WHERE id = %s AND cliente_id = %s",
        (pedido_id, cliente["id"]),
    )
    if not pedido:
        return jsonify({"error": "Pedido no encontrado"}), 404
    if pedido["estado"] != "entregado":
        return jsonify({"error": "Solo puedes calificar pedidos entregados"}), 409

    try:
        calificacion = int((request.get_json() or {}).get("calificacion"))
    except (TypeError, ValueError):
        return jsonify({"error": "La calificación debe ser un número del 1 al 5"}), 400
    if not 1 <= calificacion <= 5:
        return jsonify({"error": "La calificación debe estar entre 1 y 5"}), 400

    entrega = fetch_one("SELECT id, calificacion FROM entregas WHERE pedido_id = %s", (pedido_id,))
    if entrega and entrega["calificacion"] is not None:
        return jsonify({"error": "Este pedido ya fue calificado"}), 409

    if entrega:
        execute("UPDATE entregas SET calificacion = %s WHERE id = %s", (calificacion, entrega["id"]))
    else:
        direccion = fetch_one("SELECT direccion_entrega FROM pedidos WHERE id = %s", (pedido_id,))["direccion_entrega"]
        execute(
            """INSERT INTO entregas (pedido_id, direccion, fecha_entrega, estado, calificacion)
               VALUES (%s, %s, CURDATE(), 'entregado', %s)""",
            (pedido_id, direccion or "Sin dirección registrada", calificacion),
        )
    return jsonify({"calificacion": calificacion}), 201
