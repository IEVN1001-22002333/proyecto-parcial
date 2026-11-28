CREATE DATABASE IF NOT EXISTS dashboard_muebles CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE dashboard_muebles;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS restos, mermas, ordenes_materiales, producto_materiales, movimientos_materia_prima, compras, materias_primas,
  orden_materiales, orden_empleados, compra_detalles, inventario, cupones,
  entregas, pagos, pedido_detalles, pedidos, movimientos_inventario, ordenes_produccion, proveedores,
  empleados, productos, clientes, metricas_mercadeo, usuarios;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE usuarios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  correo VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  rol ENUM('admin', 'cliente') NOT NULL DEFAULT 'cliente',
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE clientes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NULL UNIQUE,
  nombre VARCHAR(150) NOT NULL,
  correo VARCHAR(150),
  ciudad VARCHAR(100),
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE SET NULL
);

CREATE TABLE productos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(30) NULL UNIQUE,
  nombre VARCHAR(100) NOT NULL,
  foto_url VARCHAR(255),
  descripcion TEXT,
  medidas VARCHAR(100),
  largo_m DECIMAL(8,3) NULL,
  ancho_m DECIMAL(8,3) NULL,
  alto_m DECIMAL(8,3) NULL,
  peso_kg DECIMAL(6,2),
  carga_maxima VARCHAR(100),
  tiempo_armado_min INT,
  garantia_meses INT NOT NULL DEFAULT 12,
  precio_base DECIMAL(10,2) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  stock_minimo INT NOT NULL DEFAULT 0,
  activo TINYINT(1) NOT NULL DEFAULT 1
);

CREATE TABLE movimientos_inventario (
  id INT AUTO_INCREMENT PRIMARY KEY,
  producto_id INT NOT NULL,
  tipo ENUM('entrada', 'salida') NOT NULL,
  cantidad INT NOT NULL,
  motivo VARCHAR(150),
  fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE CASCADE
);

CREATE TABLE proveedores (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(150) NOT NULL,
  material_suministrado VARCHAR(150),
  correo VARCHAR(150),
  dias_entrega INT,
  estado ENUM('activo', 'revisar') NOT NULL DEFAULT 'activo'
);

CREATE TABLE materias_primas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(30) NULL UNIQUE,
  nombre VARCHAR(150) NOT NULL,
  unidad VARCHAR(20) NOT NULL,
  largo_cm DECIMAL(10,2) NULL,
  ancho_cm DECIMAL(10,2) NULL,
  existencia DECIMAL(14,6) NOT NULL DEFAULT 0,
  stock_minimo DECIMAL(14,6) NOT NULL DEFAULT 0,
  proveedor_id INT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  FOREIGN KEY (proveedor_id) REFERENCES proveedores(id) ON DELETE SET NULL,
  CONSTRAINT chk_materia_existencia CHECK (existencia >= 0)
);

CREATE TABLE producto_materiales (
  producto_id INT NOT NULL,
  materia_id INT NOT NULL,
  largo_cm DECIMAL(10,2) NULL,
  ancho_cm DECIMAL(10,2) NULL,
  piezas INT NOT NULL DEFAULT 1,
  cantidad DECIMAL(14,6) NOT NULL,
  PRIMARY KEY (producto_id, materia_id),
  FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE CASCADE,
  FOREIGN KEY (materia_id) REFERENCES materias_primas(id)
);

CREATE TABLE movimientos_materia_prima (
  id INT AUTO_INCREMENT PRIMARY KEY,
  materia_id INT NOT NULL,
  tipo ENUM('entrada', 'salida') NOT NULL,
  cantidad DECIMAL(14,6) NOT NULL,
  motivo VARCHAR(150),
  fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (materia_id) REFERENCES materias_primas(id) ON DELETE CASCADE
);

CREATE TABLE compras (
  id INT AUTO_INCREMENT PRIMARY KEY,
  proveedor_id INT NOT NULL,
  materia_id INT NOT NULL,
  cantidad DECIMAL(14,6) NOT NULL,
  costo_total DECIMAL(12,2) NOT NULL,
  fecha DATE NOT NULL,
  FOREIGN KEY (proveedor_id) REFERENCES proveedores(id),
  FOREIGN KEY (materia_id) REFERENCES materias_primas(id)
);

CREATE TABLE empleados (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(150) NOT NULL,
  puesto VARCHAR(100) NOT NULL,
  area VARCHAR(100),
  fecha_ingreso DATE,
  estado ENUM('activo', 'prueba', 'baja') NOT NULL DEFAULT 'activo'
);

CREATE TABLE pedidos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  folio VARCHAR(20) NULL UNIQUE,
  cliente_id INT NOT NULL,
  armado_opcional TINYINT(1) NOT NULL DEFAULT 0,
  fecha_pedido DATE NOT NULL,
  fecha_entrega DATE NULL,
  direccion_entrega VARCHAR(300) NULL,
  subtotal DECIMAL(12,2) NOT NULL DEFAULT 0,
  descuento DECIMAL(12,2) NOT NULL DEFAULT 0,
  costo_armado DECIMAL(12,2) NOT NULL DEFAULT 0,
  total DECIMAL(12,2) NOT NULL DEFAULT 0,
  estado ENUM('pendiente', 'en_produccion', 'pagado', 'enviado', 'entregado') NOT NULL DEFAULT 'pendiente',
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (cliente_id) REFERENCES clientes(id)
);

CREATE TABLE pedido_detalles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL,
  producto_id INT NOT NULL,
  cantidad INT NOT NULL,
  cantidad_apartada INT NOT NULL DEFAULT 0,
  precio_unitario DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
  FOREIGN KEY (producto_id) REFERENCES productos(id)
);

CREATE TABLE pagos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL,
  monto DECIMAL(12,2) NOT NULL,
  metodo ENUM('tarjeta', 'transferencia', 'efectivo') NOT NULL,
  estado ENUM('pendiente', 'confirmado', 'rechazado') NOT NULL DEFAULT 'pendiente',
  fecha DATE NOT NULL,
  FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE
);

CREATE TABLE ordenes_produccion (
  id INT AUTO_INCREMENT PRIMARY KEY,
  producto_id INT NOT NULL,
  piezas INT NOT NULL,
  etapa ENUM('por_iniciar', 'en_proceso', 'terminado') NOT NULL DEFAULT 'por_iniciar',
  fecha_inicio DATE NULL,
  fecha_fin DATE NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (producto_id) REFERENCES productos(id)
);

CREATE TABLE orden_empleados (
  orden_id INT NOT NULL,
  empleado_id INT NOT NULL,
  asignado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (orden_id, empleado_id),
  FOREIGN KEY (orden_id) REFERENCES ordenes_produccion(id) ON DELETE CASCADE,
  FOREIGN KEY (empleado_id) REFERENCES empleados(id) ON DELETE CASCADE
);

CREATE TABLE ordenes_materiales (
  orden_id INT NOT NULL,
  materia_id INT NOT NULL,
  cantidad DECIMAL(14,6) NOT NULL,
  medido TINYINT(1) NOT NULL DEFAULT 0,
  tablas INT NOT NULL DEFAULT 0,
  PRIMARY KEY (orden_id, materia_id),
  FOREIGN KEY (orden_id) REFERENCES ordenes_produccion(id) ON DELETE CASCADE,
  FOREIGN KEY (materia_id) REFERENCES materias_primas(id)
);

CREATE TABLE restos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  materia_id INT NOT NULL,
  largo_cm DECIMAL(10,2) NOT NULL,
  ancho_cm DECIMAL(10,2) NULL,
  estado ENUM('disponible', 'usado', 'descartado') NOT NULL DEFAULT 'disponible',
  origen VARCHAR(100) NULL,
  origen_orden_id INT NULL,
  usado_en_orden_id INT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (materia_id) REFERENCES materias_primas(id) ON DELETE CASCADE,
  FOREIGN KEY (origen_orden_id) REFERENCES ordenes_produccion(id) ON DELETE SET NULL,
  FOREIGN KEY (usado_en_orden_id) REFERENCES ordenes_produccion(id) ON DELETE SET NULL
);

CREATE TABLE mermas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  materia_id INT NOT NULL,
  largo_cm DECIMAL(10,2) NOT NULL,
  ancho_cm DECIMAL(10,2) NULL,
  motivo VARCHAR(150) NULL,
  origen_orden_id INT NULL,
  recuperable TINYINT(1) NOT NULL DEFAULT 1,
  fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (materia_id) REFERENCES materias_primas(id) ON DELETE CASCADE,
  FOREIGN KEY (origen_orden_id) REFERENCES ordenes_produccion(id) ON DELETE SET NULL
);

CREATE TABLE entregas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL UNIQUE,
  direccion VARCHAR(255) NOT NULL,
  paqueteria VARCHAR(80),
  numero_guia VARCHAR(80),
  fecha_envio DATE NULL,
  fecha_entrega DATE NULL,
  estado ENUM('pendiente', 'en_ruta', 'entregado') NOT NULL DEFAULT 'pendiente',
  calificacion TINYINT NULL,
  dano_traslado TINYINT(1) NOT NULL DEFAULT 0,
  FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
  CHECK (calificacion IS NULL OR calificacion BETWEEN 1 AND 5)
);

CREATE TABLE metricas_mercadeo (
  id INT AUTO_INCREMENT PRIMARY KEY,
  fecha DATE NOT NULL UNIQUE,
  visitas INT NOT NULL DEFAULT 0,
  seguidores INT NOT NULL DEFAULT 0,
  gasto_publicidad DECIMAL(12,2) NOT NULL DEFAULT 0
);
