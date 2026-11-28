import uuid
from flask import Blueprint, request, jsonify, send_from_directory
from app.config import Config
from app.db import fetch_all, fetch_one, execute
from app.utils.auth import admin_required
from app.services.restos_service import pieza_en_tabla, recuperar_mermas
from app.utils.crud import combinar, actualizar, formatear, obligatorio_faltante
from app.utils.codigos import asignar_sku
from app.utils.fotos import guardar_foto

catalogo_bp = Blueprint("catalogo", __name__)

COLUMNAS = "id, sku, nombre, foto_url, descripcion, medidas, largo_m, ancho_m, alto_m, peso_kg, carga_maxima, tiempo_armado_min, garantia_meses, precio_base, stock_minimo, activo"
CAMPOS_EDITABLES = ["nombre", "foto_url", "descripcion", "medidas", "largo_m", "ancho_m", "alto_m", "garantia_meses", "peso_kg",
                    "carga_maxima", "tiempo_armado_min", "precio_base", "stock_minimo", "activo"]
FORMATOS_FOTO = ("png", "jpg", "jpeg", "webp")


def validar_medidas(data):
    largo, ancho, alto = data.get("largo_m"), data.get("ancho_m"), data.get("alto_m")
    if any(valor in (None, "") for valor in (largo, ancho, alto)):
        return None, "El largo, el ancho y el alto en metros son obligatorios"
    try:
        largo = float(largo)
        ancho = float(ancho)
        alto = float(alto)
    except (TypeError, ValueError):
        return None, "Las medidas deben ser números en metros"
    if largo <= 0 or ancho <= 0 or alto <= 0:
        return None, "Las medidas deben ser mayores a 0"
    partes = [f"{largo:g}", f"{ancho:g}", f"{alto:g}"]
    return {"largo_m": largo, "ancho_m": ancho, "alto_m": alto, "medidas": " × ".join(partes) + " m"}, None


def validar_lista_materiales(materiales):
    lineas = []
    vistos = set()
    for material in materiales or []:
        try:
            materia_id = int(material.get("materia_id"))
        except (TypeError, ValueError, AttributeError):
            return None, "Cada material necesita una materia prima"
        if materia_id in vistos:
            return None, "Una materia prima no puede repetirse en la lista"
        materia = fetch_one("SELECT nombre, largo_cm, ancho_cm FROM materias_primas WHERE id = %s", (materia_id,))
        if not materia:
            return None, f"Materia prima {materia_id} no encontrada"

        uso_largo, uso_ancho = material.get("largo_cm"), material.get("ancho_cm")
        piezas = 1
        if uso_largo not in (None, "") or uso_ancho not in (None, ""):
            if materia["largo_cm"] is None:
                return None, f"{materia['nombre']} no tiene medida estándar; define su largo en el inventario"
            lineal = materia["ancho_cm"] is None
            try:
                uso_largo = float(uso_largo)
                uso_ancho = None if lineal else float(uso_ancho)
            except (TypeError, ValueError):
                return None, "Las medidas usadas deben ser números"
            if uso_largo <= 0 or (uso_ancho is not None and uso_ancho <= 0):
                return None, "Las medidas usadas deben ser mayores a 0"
            if lineal:
                cantidad = uso_largo / float(materia["largo_cm"])
            else:
                cantidad = (uso_largo * uso_ancho) / (float(materia["largo_cm"]) * float(materia["ancho_cm"]))
            if cantidad > 1:
                return None, f"La pieza es más grande que una unidad de {materia['nombre']}"
            if not lineal and not pieza_en_tabla((float(materia["largo_cm"]), float(materia["ancho_cm"])), (uso_largo, uso_ancho)):
                return None, f"La pieza no cabe en la tabla de {materia['nombre']} ({float(materia['largo_cm']):g} × {float(materia['ancho_cm']):g} cm)"
            try:
                piezas = material.get("piezas")
                piezas = 1 if piezas in (None, "") else int(piezas)
            except (TypeError, ValueError):
                return None, "Las piezas deben ser un número entero"
            if piezas < 1:
                return None, "Las piezas por mueble deben ser al menos 1"
            cantidad = cantidad * piezas
        else:
            uso_largo = uso_ancho = None
            try:
                cantidad = float(material.get("cantidad"))
            except (TypeError, ValueError):
                return None, "Cada material necesita una cantidad"
            if cantidad <= 0:
                return None, "La cantidad debe ser mayor a 0"

        vistos.add(materia_id)
        lineas.append((materia_id, uso_largo, uso_ancho, piezas, cantidad))
    return lineas, None


def guardar_lista_materiales(producto_id, lineas):
    execute("DELETE FROM producto_materiales WHERE producto_id = %s", (producto_id,))
    for materia_id, uso_largo, uso_ancho, piezas, cantidad in lineas:
        execute(
            "INSERT INTO producto_materiales (producto_id, materia_id, largo_cm, ancho_cm, piezas, cantidad) VALUES (%s, %s, %s, %s, %s, %s)",
            (producto_id, materia_id, uso_largo, uso_ancho, piezas, cantidad),
        )


@catalogo_bp.route("/productos", methods=["GET"])
@admin_required
def listar_productos():
    q = (request.args.get("q") or "").strip()
    like = f"%{q}%"
    productos = fetch_all(
        f"SELECT {COLUMNAS} FROM productos WHERE (%s = '' OR nombre LIKE %s OR sku LIKE %s) ORDER BY nombre",
        (q, like, like),
    )
    return jsonify([formatear(p) for p in productos])


@catalogo_bp.route("/productos/<int:producto_id>", methods=["GET"])
@admin_required
def obtener_producto(producto_id):
    producto = fetch_one(f"SELECT {COLUMNAS} FROM productos WHERE id = %s", (producto_id,))
    if not producto:
        return jsonify({"error": "Producto no encontrado"}), 404
    return jsonify(formatear(producto))


@catalogo_bp.route("/productos", methods=["POST"])
@admin_required
def crear_producto():
    data = request.get_json() or {}
    nombre = (data.get("nombre") or "").strip()
    if not nombre or data.get("precio_base") is None:
        return jsonify({"error": "Nombre y precio base son obligatorios"}), 400
    try:
        garantia_meses = int(data.get("garantia_meses"))
        if garantia_meses < 1:
            raise ValueError()
    except (TypeError, ValueError):
        return jsonify({"error": "La garantía debe ser un número entero de meses mayor a 0"}), 400

    lineas, error = validar_lista_materiales(data.get("materiales"))
    if error:
        return jsonify({"error": error}), 400
    medidas, error = validar_medidas(data)
    if error:
        return jsonify({"error": error}), 400
    medidas = medidas or {"largo_m": None, "ancho_m": None, "alto_m": None, "medidas": data.get("medidas")}

    nuevo_id = execute(
        """INSERT INTO productos (nombre, foto_url, descripcion, medidas, largo_m, ancho_m, alto_m,
                                  peso_kg, carga_maxima, tiempo_armado_min, garantia_meses, precio_base, stock_minimo, activo)
           VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)""",
        (nombre, data.get("foto_url"), data.get("descripcion"),
         medidas["medidas"], medidas["largo_m"], medidas["ancho_m"], medidas["alto_m"], data.get("peso_kg"), data.get("carga_maxima"), data.get("tiempo_armado_min"), garantia_meses,
         data.get("precio_base"), data.get("stock_minimo") or 0, int(bool(data.get("activo", True)))),
    )
    sku = asignar_sku("productos", nuevo_id)
    guardar_lista_materiales(nuevo_id, lineas)
    recuperadas = recuperar_mermas([linea[0] for linea in lineas])
    return jsonify({"id": nuevo_id, "sku": sku, "mermas_recuperadas": recuperadas}), 201


@catalogo_bp.route("/productos/<int:producto_id>", methods=["PUT"])
@admin_required
def actualizar_producto(producto_id):
    producto = fetch_one(f"SELECT {COLUMNAS} FROM productos WHERE id = %s", (producto_id,))
    if not producto:
        return jsonify({"error": "Producto no encontrado"}), 404

    data = request.get_json() or {}
    lineas = None
    if "materiales" in data:
        lineas, error = validar_lista_materiales(data["materiales"])
        if error:
            return jsonify({"error": error}), 400

    medidas = None
    if any(campo in data for campo in ("largo_m", "ancho_m", "alto_m")):
        medidas, error = validar_medidas(data)
        if error:
            return jsonify({"error": error}), 400

    valores = combinar(producto, data, CAMPOS_EDITABLES)
    if "garantia_meses" in data:
        try:
            valores["garantia_meses"] = int(data["garantia_meses"])
            if valores["garantia_meses"] < 1:
                raise ValueError()
        except (TypeError, ValueError):
            return jsonify({"error": "La garantía debe ser un número entero de meses mayor a 0"}), 400
    falta = obligatorio_faltante(valores, {"nombre": "El nombre", "precio_base": "El precio base"})
    if falta:
        return jsonify({"error": falta}), 400
    valores["stock_minimo"] = valores["stock_minimo"] or 0
    if medidas:
        valores.update(medidas)
    actualizar("productos", producto_id, valores)
    recuperadas = 0
    if lineas is not None:
        guardar_lista_materiales(producto_id, lineas)
        recuperadas = recuperar_mermas([linea[0] for linea in lineas])
    return jsonify({"mensaje": "Producto actualizado", "mermas_recuperadas": recuperadas})


@catalogo_bp.route("/productos/<int:producto_id>", methods=["DELETE"])
@admin_required
def eliminar_producto(producto_id):
    if not fetch_one("SELECT id FROM productos WHERE id = %s", (producto_id,)):
        return jsonify({"error": "Producto no encontrado"}), 404
    if fetch_one("SELECT id FROM pedido_detalles WHERE producto_id = %s LIMIT 1", (producto_id,)):
        return jsonify({"error": "El producto tiene pedidos y no se puede eliminar"}), 409
    if fetch_one("SELECT id FROM ordenes_produccion WHERE producto_id = %s LIMIT 1", (producto_id,)):
        return jsonify({"error": "El producto tiene órdenes de producción y no se puede eliminar"}), 409
    execute("DELETE FROM productos WHERE id = %s", (producto_id,))
    return jsonify({"mensaje": "Producto eliminado"})


@catalogo_bp.route("/productos/<int:producto_id>/materiales", methods=["GET"])
@admin_required
def obtener_materiales(producto_id):
    materiales = fetch_all(
        """SELECT pm.materia_id, mp.nombre, mp.unidad, mp.largo_cm AS materia_largo_cm, mp.ancho_cm AS materia_ancho_cm,
                  pm.largo_cm, pm.ancho_cm, pm.piezas, pm.cantidad
           FROM producto_materiales pm
           JOIN materias_primas mp ON mp.id = pm.materia_id
           WHERE pm.producto_id = %s
           ORDER BY mp.nombre""",
        (producto_id,),
    )
    return jsonify(materiales)


@catalogo_bp.route("/productos/<int:producto_id>/foto", methods=["POST"])
@admin_required
def subir_foto(producto_id):
    if not fetch_one("SELECT id FROM productos WHERE id = %s", (producto_id,)):
        return jsonify({"error": "Producto no encontrado"}), 404

    archivo = request.files.get("foto")
    if not archivo or not archivo.filename or "." not in archivo.filename:
        return jsonify({"error": "Selecciona una imagen"}), 400
    extension = archivo.filename.rsplit(".", 1)[1].lower()
    if extension not in FORMATOS_FOTO:
        return jsonify({"error": "Formato no permitido (png, jpg, jpeg o webp)"}), 400

    nombre = f"producto_{producto_id}_{uuid.uuid4().hex[:8]}.{extension}"
    guardar_foto(archivo, nombre)

    foto_url = f"fotos/{nombre}"
    execute("UPDATE productos SET foto_url = %s WHERE id = %s", (foto_url, producto_id))
    return jsonify({"foto_url": foto_url}), 201



@catalogo_bp.route("/fotos/<path:nombre>", methods=["GET"])
def servir_foto(nombre):
    """Respaldo: sirve la foto desde la misma carpeta donde se guardan (frontend/public/fotos).
    El frontend la usa si su propio servidor aún no ve el archivo recién subido."""
    return send_from_directory(Config.UPLOAD_DIR, nombre)
