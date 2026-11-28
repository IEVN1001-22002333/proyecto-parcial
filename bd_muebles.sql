-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Nov 28, 2026 at 07:33 AM
-- Server version: 8.4.3
-- PHP Version: 8.3.33

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `dashboard_muebles`
--

-- --------------------------------------------------------

--
-- Table structure for table `clientes`
--

CREATE TABLE `clientes` (
  `id` int NOT NULL,
  `usuario_id` int DEFAULT NULL,
  `nombre` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ciudad` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `creado_en` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `clientes`
--

INSERT INTO `clientes` (`id`, `usuario_id`, `nombre`, `correo`, `ciudad`, `creado_en`) VALUES
(1, 2, 'Mariana Ocampo Fuentes', 'mariana.ocampo@correo.example.mx', 'León', '2026-06-10 11:20:00'),
(2, 3, 'Luis Fernando Barrientos', 'lf.barrientos@correo.example.mx', 'Guadalajara', '2026-06-12 18:05:00'),
(3, 4, 'Karla Gutiérrez Mora', 'karla.gutierrez@correo.example.mx', 'Querétaro', '2026-07-03 10:40:00'),
(4, 5, 'Andrés Beltrán Cisneros', 'andres.beltran@correo.example.mx', 'Ciudad de México', '2026-07-15 16:30:00'),
(5, 6, 'Ximena Paredes Lozano', 'ximena.paredes@correo.example.mx', 'Monterrey', '2026-08-01 12:10:00'),
(6, 7, 'Ricardo Domínguez Soto', 'ricardo.dominguez@correo.example.mx', 'Puebla', '2026-08-10 09:55:00'),
(7, 8, 'Valeria Escamilla Rojas', 'valeria.escamilla@correo.example.mx', 'Irapuato', '2026-08-28 14:25:00'),
(8, 9, 'Fernando Tapia Contreras', 'fernando.tapia@correo.example.mx', 'Celaya', '2026-09-05 17:45:00'),
(9, 10, 'Sofía Lara Villanueva', 'sofia.lara@correo.example.mx', 'Aguascalientes', '2026-09-20 13:00:00'),
(10, 11, 'Emilio Cervantes Ibarra', 'emilio.cervantes@correo.example.mx', 'San Miguel de Allende', '2026-10-01 10:15:00'),
(11, NULL, 'Posada Los Arcos S.A. de C.V.', 'compras@posadalosarcos.example.mx', 'Silao', '2026-10-20 12:00:00'),
(12, NULL, 'Carolina Medina Ríos', 'carolina.medina@correo.example.mx', 'Morelia', '2026-11-18 19:30:00'),
(13, 13, 'rafael camacho', 'rafa@correo.com', 'leon', '2026-11-28 05:52:00');

-- --------------------------------------------------------

--
-- Table structure for table `compras`
--

CREATE TABLE `compras` (
  `id` int NOT NULL,
  `proveedor_id` int NOT NULL,
  `materia_id` int NOT NULL,
  `cantidad` decimal(14,6) NOT NULL,
  `costo_total` decimal(12,2) NOT NULL,
  `fecha` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `compras`
--

INSERT INTO `compras` (`id`, `proveedor_id`, `materia_id`, `cantidad`, `costo_total`, `fecha`) VALUES
(1, 1, 1, 30.000000, 18600.00, '2026-06-01'),
(2, 1, 2, 20.000000, 10800.00, '2026-06-01'),
(3, 1, 3, 10.000000, 2380.00, '2026-06-01'),
(4, 2, 5, 40.000000, 2320.00, '2026-06-02'),
(5, 2, 6, 60.000000, 5160.00, '2026-06-02'),
(6, 2, 7, 40.000000, 3840.00, '2026-06-02'),
(7, 2, 8, 20.000000, 3640.00, '2026-06-02'),
(8, 3, 9, 10.000000, 620.00, '2026-06-03'),
(9, 3, 10, 20.000000, 1500.00, '2026-06-03'),
(10, 3, 11, 30.000000, 2940.00, '2026-06-03'),
(11, 3, 12, 20.000000, 340.00, '2026-06-03'),
(12, 3, 13, 84.000000, 3864.00, '2026-06-03'),
(13, 4, 14, 2800.000000, 1176.00, '2026-06-03'),
(14, 4, 15, 200.000000, 620.00, '2026-06-03'),
(15, 4, 16, 150.000000, 825.00, '2026-06-03'),
(16, 4, 17, 1000.000000, 550.00, '2026-06-03'),
(17, 7, 4, 600.000000, 4080.00, '2026-06-04'),
(18, 5, 21, 36.000000, 6804.00, '2026-06-04'),
(19, 5, 22, 125.000000, 875.00, '2026-06-04'),
(20, 5, 23, 8.000000, 736.00, '2026-06-04'),
(21, 8, 18, 240.000000, 1152.00, '2026-06-05'),
(22, 8, 19, 30.000000, 870.00, '2026-06-05'),
(23, 8, 20, 50.000000, 425.00, '2026-06-05'),
(24, 6, 24, 150.000000, 2325.00, '2026-06-05'),
(25, 6, 25, 350.000000, 1120.00, '2026-06-05'),
(26, 6, 26, 100.000000, 1100.00, '2026-06-05'),
(27, 6, 27, 200.000000, 1900.00, '2026-06-05'),
(28, 3, 10, 10.000000, 772.50, '2026-08-26'),
(29, 3, 11, 40.000000, 4037.60, '2026-08-26'),
(30, 3, 12, 20.000000, 350.20, '2026-08-26'),
(31, 3, 13, 72.000000, 3411.36, '2026-08-26'),
(32, 1, 1, 50.000000, 31930.00, '2026-09-02'),
(33, 1, 2, 30.000000, 16686.00, '2026-09-02'),
(34, 1, 3, 10.000000, 2451.40, '2026-09-02'),
(35, 2, 6, 60.000000, 5314.80, '2026-09-08'),
(36, 2, 7, 40.000000, 3955.20, '2026-09-08'),
(37, 2, 8, 10.000000, 1874.60, '2026-09-08'),
(38, 5, 21, 20.000000, 3893.40, '2026-09-10'),
(39, 5, 22, 150.000000, 1081.50, '2026-09-10'),
(40, 5, 23, 8.000000, 758.08, '2026-09-10'),
(41, 6, 24, 150.000000, 2394.75, '2026-09-12'),
(42, 6, 25, 500.000000, 1648.00, '2026-09-12'),
(43, 6, 26, 100.000000, 1133.00, '2026-09-12'),
(44, 6, 27, 100.000000, 978.50, '2026-09-12'),
(45, 4, 14, 2600.000000, 1124.76, '2026-09-15'),
(46, 4, 15, 300.000000, 957.90, '2026-09-15'),
(47, 4, 16, 50.000000, 283.25, '2026-09-15'),
(48, 4, 17, 1000.000000, 566.50, '2026-09-15'),
(49, 8, 18, 360.000000, 1779.84, '2026-09-17'),
(50, 8, 19, 10.000000, 298.70, '2026-09-17'),
(51, 7, 4, 600.000000, 4202.40, '2026-09-22');

-- --------------------------------------------------------

--
-- Table structure for table `empleados`
--

CREATE TABLE `empleados` (
  `id` int NOT NULL,
  `nombre` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `puesto` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `area` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_ingreso` date DEFAULT NULL,
  `estado` enum('activo','prueba','baja') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'activo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `empleados`
--

INSERT INTO `empleados` (`id`, `nombre`, `puesto`, `area`, `fecha_ingreso`, `estado`) VALUES
(1, 'Ernesto Villalobos Ramírez', 'Maestro carpintero', 'Producción', '2023-02-06', 'activo'),
(2, 'Mónica Ibarra Salas', 'Operadora de corte', 'Corte', '2023-08-14', 'activo'),
(3, 'Jorge Luis Camacho Prado', 'Armador', 'Ensamble', '2024-01-15', 'activo'),
(4, 'Patricia Núñez Orozco', 'Barnizadora', 'Barnizado', '2024-05-20', 'activo'),
(5, 'Rodrigo Arellano Pérez', 'Carpintero', 'Producción', '2024-09-02', 'activo'),
(6, 'Daniela Rangel Torres', 'Empacadora', 'Logística', '2025-03-10', 'activo'),
(7, 'Iván Zavala Mendoza', 'Ayudante general', 'Producción', '2026-08-17', 'prueba'),
(8, 'Salvador Montoya Gil', 'Almacenista', 'Almacén', '2022-11-21', 'activo'),
(9, 'Héctor Palomares Reyes', 'Carpintero', 'Producción', '2022-04-04', 'baja');

-- --------------------------------------------------------

--
-- Table structure for table `entregas`
--

CREATE TABLE `entregas` (
  `id` int NOT NULL,
  `pedido_id` int NOT NULL,
  `direccion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `paqueteria` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `numero_guia` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_envio` date DEFAULT NULL,
  `fecha_entrega` date DEFAULT NULL,
  `estado` enum('pendiente','en_ruta','entregado') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `calificacion` tinyint DEFAULT NULL,
  `dano_traslado` tinyint(1) NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `entregas`
--

INSERT INTO `entregas` (`id`, `pedido_id`, `direccion`, `paqueteria`, `numero_guia`, `fecha_envio`, `fecha_entrega`, `estado`, `calificacion`, `dano_traslado`) VALUES
(1, 1, 'Blvd. Hidalgo 1450, Col. Jardines del Moral, León, Gto.', 'Entrega propia (León)', 'LOC-000001', '2026-06-26', '2026-07-01', 'entregado', 5, 0),
(2, 2, 'Av. Vallarta 3820, Col. Vallarta Poniente, Guadalajara, Jal.', 'Estafeta', 'EST-8830412771', '2026-07-02', '2026-07-06', 'entregado', 4, 0),
(3, 3, 'Calle Corregidora 214, Col. Centro, Querétaro, Qro.', 'Paquetexpress', 'PQX-5521907733', '2026-07-24', '2026-07-27', 'entregado', 5, 0),
(4, 4, 'Av. Insurgentes Sur 1602, Col. Crédito Constructor, Ciudad de México', 'DHL Express', 'DHL-3340918820', '2026-07-31', '2026-08-04', 'entregado', 4, 0),
(5, 5, 'Calle Río Pánuco 305, Col. del Valle, San Pedro Garza García, N.L.', 'Tres Guerras', 'TG-77120045', '2026-08-22', '2026-08-26', 'entregado', 5, 0),
(6, 6, 'Calle 5 de Mayo 78, Col. Centro, Puebla, Pue.', 'Estafeta', 'EST-8830977410', '2026-08-29', '2026-09-02', 'entregado', 3, 1),
(7, 7, 'Calle Allende 412, Col. Centro, Irapuato, Gto.', 'Entrega propia (León)', 'LOC-000007', '2026-09-12', '2026-09-17', 'entregado', 5, 0),
(8, 8, 'Av. Constituyentes 960, Col. Residencial, Celaya, Gto.', 'Paquetexpress', 'PQX-5524410982', '2026-09-28', '2026-10-02', 'entregado', 4, 0),
(9, 9, 'Calle Mirador 45, Col. Lomas del Campestre, Aguascalientes, Ags.', 'Estafeta', 'EST-8831450026', '2026-10-16', NULL, 'en_ruta', NULL, 0),
(10, 10, 'Calle Hernández Macías 77, Col. Centro, San Miguel de Allende, Gto.', NULL, NULL, NULL, NULL, 'pendiente', NULL, 0);

-- --------------------------------------------------------

--
-- Table structure for table `materias_primas`
--

CREATE TABLE `materias_primas` (
  `id` int NOT NULL,
  `sku` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nombre` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `largo_cm` decimal(10,2) DEFAULT NULL,
  `ancho_cm` decimal(10,2) DEFAULT NULL,
  `existencia` decimal(14,6) NOT NULL DEFAULT '0.000000',
  `stock_minimo` decimal(14,6) NOT NULL DEFAULT '0.000000',
  `proveedor_id` int DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `materias_primas`
--

INSERT INTO `materias_primas` (`id`, `sku`, `nombre`, `unidad`, `largo_cm`, `ancho_cm`, `existencia`, `stock_minimo`, `proveedor_id`, `activo`) VALUES
(1, 'MP-001', 'Tablero MDF 18 mm, 122 x 244 cm', 'tablero', 244.00, 122.00, 18.000000, 8.000000, 1, 1),
(2, 'MP-002', 'Tablero aglomerado melaminizado blanco 18 mm, 122 x 244 cm', 'tablero', 244.00, 122.00, 19.300000, 6.000000, 1, 1),
(3, 'MP-003', 'Lámina MDF 6 mm para respaldos y fondos, 122 x 244 cm', 'lámina', 244.00, 122.00, 3.500000, 3.000000, 1, 1),
(4, 'MP-004', 'Canto de PVC 22 mm (rollo de 100 m)', 'metro', NULL, 2.20, 323.000000, 60.000000, 7, 1),
(5, 'MP-005', 'Pino 1 x 2 in (19 x 38 mm) seco en estufa, 2.44 m', 'pieza', 244.00, 3.80, 4.000000, 10.000000, 2, 1),
(6, 'MP-006', 'Pino 1 x 3 in (19 x 64 mm) seco en estufa, 2.44 m', 'pieza', 244.00, 6.40, 26.000000, 10.000000, 2, 1),
(7, 'MP-007', 'Pino 2 x 2 in (38 x 38 mm) seco en estufa, 2.44 m', 'pieza', 244.00, 3.80, 16.000000, 12.000000, 2, 1),
(8, 'MP-008', 'Pino 2 x 3 in (38 x 64 mm) seco en estufa, 3.05 m', 'pieza', 305.00, 6.40, 10.836065, 6.000000, 2, 1),
(9, 'MP-009', 'Corredera metálica de 25 cm (par)', 'par', 25.00, NULL, 4.000000, 4.000000, 3, 1),
(10, 'MP-010', 'Corredera metálica de 30 cm (par)', 'par', 30.00, NULL, 2.000000, 6.000000, 3, 1),
(11, 'MP-011', 'Corredera metálica de 40 cm (par)', 'par', 40.00, NULL, 25.000000, 8.000000, 3, 1),
(12, 'MP-012', 'Bisagra acodada para mueble, 35 mm', 'pieza', NULL, NULL, 20.000000, 24.000000, 3, 1),
(13, 'MP-013', 'Tirador vintage de latón envejecido, 96 mm', 'pieza', NULL, NULL, 22.000000, 12.000000, 3, 1),
(14, 'MP-014', 'Tornillo para madera 1-1/4 in x #8 (unidad individual)', 'pieza', NULL, NULL, 924.000000, 300.000000, 4, 1),
(15, 'MP-015', 'Perno de ensamble M6 x 40 mm con tuerca', 'pieza', NULL, NULL, 152.000000, 60.000000, 4, 1),
(16, 'MP-016', 'Escuadra metálica de 5 cm', 'pieza', NULL, NULL, 6.000000, 40.000000, 4, 1),
(17, 'MP-017', 'Taquete de madera 8 x 30 mm (unidad individual)', 'pieza', NULL, NULL, 672.000000, 400.000000, 4, 1),
(18, 'MP-018', 'Regatón nivelador M6 con base de 30 mm', 'pieza', NULL, NULL, 253.000000, 30.000000, 8, 1),
(19, 'MP-019', 'Placa metálica individual para anclaje antivuelco', 'pieza', NULL, NULL, 7.000000, 4.000000, 8, 1),
(20, 'MP-020', 'Pasacables de plástico, 60 mm', 'pieza', NULL, NULL, 14.000000, 6.000000, 8, 1),
(21, 'MP-021', 'Barniz poliuretano de alta resistencia (cubeta de 4 L)', 'litro', NULL, NULL, 0.500000, 8.000000, 5, 1),
(22, 'MP-022', 'Lija de agua grano 120, hoja de 23 x 28 cm', 'pieza', 28.00, 23.00, 79.000000, 25.000000, 5, 1),
(23, 'MP-023', 'Adhesivo blanco (PVA) para madera (cubeta de 4 L)', 'litro', NULL, NULL, 3.850000, 3.000000, 5, 1),
(24, 'MP-024', 'Cartón corrugado de doble pared (rollo de 120 cm de ancho)', 'metro', NULL, 120.00, 84.000000, 30.000000, 6, 1),
(25, 'MP-025', 'Esquinero de protección de cartón', 'pieza', NULL, NULL, 306.000000, 40.000000, 6, 1),
(26, 'MP-026', 'Espuma protectora de polietileno 5 mm (rollo de 100 cm de ancho)', 'metro', NULL, 100.00, 48.000000, 25.000000, 6, 1),
(27, 'MP-027', 'Polietileno (film) para empaque, calibre 600 (rollo de 150 cm de ancho)', 'metro', NULL, 150.00, 81.000000, 40.000000, 6, 1);

-- --------------------------------------------------------

--
-- Table structure for table `mermas`
--

CREATE TABLE `mermas` (
  `id` int NOT NULL,
  `materia_id` int NOT NULL,
  `largo_cm` decimal(10,2) NOT NULL,
  `ancho_cm` decimal(10,2) DEFAULT NULL,
  `motivo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `origen_orden_id` int DEFAULT NULL,
  `recuperable` tinyint(1) NOT NULL DEFAULT '1',
  `fecha` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `mermas`
--

INSERT INTO `mermas` (`id`, `materia_id`, `largo_cm`, `ancho_cm`, `motivo`, `origen_orden_id`, `recuperable`, `fecha`) VALUES
(1, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #2', 2, 1, '2026-06-12 08:00:00'),
(2, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #2', 2, 1, '2026-06-12 08:00:00'),
(3, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #2', 2, 1, '2026-06-12 08:00:00'),
(4, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #2', 2, 1, '2026-06-12 08:00:00'),
(5, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #2', 2, 1, '2026-06-12 08:00:00'),
(6, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #2', 2, 1, '2026-06-12 08:00:00'),
(7, 5, 17.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(8, 5, 13.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(9, 5, 13.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(10, 5, 13.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(11, 5, 13.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(12, 5, 13.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(13, 5, 13.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(14, 5, 13.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(15, 7, 5.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(16, 7, 5.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(17, 7, 5.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(18, 7, 5.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(19, 7, 5.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(20, 7, 5.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(21, 7, 5.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(22, 7, 5.00, 3.80, 'Sobrante sin uso de la orden #4', 4, 1, '2026-07-10 08:00:00'),
(23, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(24, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(25, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(26, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(27, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(28, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(29, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(30, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(31, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(32, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(33, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(34, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(35, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(36, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(37, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(38, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(39, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(40, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(41, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(42, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #5', 5, 1, '2026-07-31 08:00:00'),
(43, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(44, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(45, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(46, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(47, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(48, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(49, 6, 23.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(50, 6, 23.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(51, 6, 23.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(52, 6, 23.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(53, 6, 23.00, 6.40, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(54, 7, 3.00, 3.80, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(55, 7, 4.00, 3.80, 'Sobrante sin uso de la orden #6', 6, 1, '2026-08-07 08:00:00'),
(56, 7, 4.00, 3.80, 'Sobrante sin uso de la orden #7', 7, 1, '2026-08-21 08:00:00'),
(57, 7, 4.00, 3.80, 'Sobrante sin uso de la orden #8', 8, 1, '2026-09-04 08:00:00'),
(58, 7, 4.00, 3.80, 'Sobrante sin uso de la orden #8', 8, 1, '2026-09-04 08:00:00'),
(59, 7, 4.00, 3.80, 'Sobrante sin uso de la orden #8', 8, 1, '2026-09-04 08:00:00'),
(60, 7, 4.00, 3.80, 'Sobrante sin uso de la orden #8', 8, 1, '2026-09-04 08:00:00'),
(61, 7, 8.00, 3.80, 'Sobrante sin uso de la orden #9', 9, 1, '2026-09-11 08:00:00'),
(62, 5, 10.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(63, 5, 14.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(64, 5, 14.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(65, 5, 14.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(66, 5, 14.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(67, 5, 14.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(68, 5, 14.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(69, 5, 14.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(70, 5, 4.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(71, 5, 4.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(72, 5, 4.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(73, 5, 4.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(74, 5, 4.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(75, 5, 4.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(76, 5, 4.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(77, 5, 4.00, 3.80, 'Sobrante sin uso de la orden #10', 10, 1, '2026-09-25 08:00:00'),
(78, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(79, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(80, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(81, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(82, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(83, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(84, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(85, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(86, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(87, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(88, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(89, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(90, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(91, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(92, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(93, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #11', 11, 1, '2026-10-02 08:00:00'),
(94, 5, 4.00, 3.80, 'Sobrante sin uso de la orden #12', 12, 1, '2026-10-16 08:00:00'),
(95, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #12', 12, 1, '2026-10-16 08:00:00'),
(96, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #12', 12, 1, '2026-10-16 08:00:00'),
(97, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #12', 12, 1, '2026-10-16 08:00:00'),
(98, 5, 19.00, 3.80, 'Sobrante sin uso de la orden #12', 12, 1, '2026-10-16 08:00:00'),
(99, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(100, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(101, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(102, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(103, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(104, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(105, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(106, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(107, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(108, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(109, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(110, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(111, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(112, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(113, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(114, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(115, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(116, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(117, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(118, 6, 19.00, 6.40, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(119, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(120, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(121, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(122, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(123, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(124, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(125, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(126, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(127, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(128, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(129, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(130, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #13', 13, 1, '2026-11-06 08:00:00'),
(131, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(132, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(133, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(134, 6, 6.00, 6.40, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(135, 6, 23.00, 6.40, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(136, 6, 23.00, 6.40, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(137, 6, 23.00, 6.40, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(138, 7, 1.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(139, 7, 1.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(140, 7, 1.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(141, 7, 1.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(142, 7, 1.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(143, 7, 1.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(144, 7, 1.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(145, 7, 4.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(146, 7, 5.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(147, 7, 6.00, 3.80, 'Sobrante sin uso de la orden #14', 14, 1, '2026-11-13 08:00:00'),
(148, 6, 23.00, 6.40, 'Sobrante sin uso de la orden #15', 15, 1, '2026-11-20 08:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `metricas_mercadeo`
--

CREATE TABLE `metricas_mercadeo` (
  `id` int NOT NULL,
  `fecha` date NOT NULL,
  `visitas` int NOT NULL DEFAULT '0',
  `seguidores` int NOT NULL DEFAULT '0',
  `gasto_publicidad` decimal(12,2) NOT NULL DEFAULT '0.00'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `metricas_mercadeo`
--

INSERT INTO `metricas_mercadeo` (`id`, `fecha`, `visitas`, `seguidores`, `gasto_publicidad`) VALUES
(1, '2026-08-17', 1840, 3120, 2500.00),
(2, '2026-08-24', 1925, 3185, 2500.00),
(3, '2026-08-31', 2010, 3260, 3000.00),
(4, '2026-09-07', 1880, 3310, 2800.00),
(5, '2026-09-14', 2210, 3400, 3200.00),
(6, '2026-09-21', 2340, 3490, 3500.00),
(7, '2026-09-28', 2290, 3555, 3500.00),
(8, '2026-10-05', 2480, 3640, 3800.00),
(9, '2026-10-12', 2650, 3730, 4000.00),
(10, '2026-10-19', 2590, 3800, 4000.00),
(11, '2026-10-26', 2830, 3905, 4500.00),
(12, '2026-11-02', 3120, 4020, 5200.00),
(13, '2026-11-09', 3480, 4180, 6500.00),
(14, '2026-11-16', 3950, 4350, 7500.00),
(15, '2026-11-23', 3720, 4460, 6800.00);

-- --------------------------------------------------------

--
-- Table structure for table `movimientos_inventario`
--

CREATE TABLE `movimientos_inventario` (
  `id` int NOT NULL,
  `producto_id` int NOT NULL,
  `tipo` enum('entrada','salida') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `cantidad` int NOT NULL,
  `motivo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `movimientos_inventario`
--

INSERT INTO `movimientos_inventario` (`id`, `producto_id`, `tipo`, `cantidad`, `motivo`, `fecha`) VALUES
(1, 1, 'entrada', 6, 'Orden de producción 1 terminada', '2026-06-19 17:30:00'),
(2, 1, 'salida', 1, 'Apartado pedido #1001', '2026-06-24 10:00:00'),
(3, 2, 'entrada', 5, 'Orden de producción 2 terminada', '2026-06-30 17:30:00'),
(4, 2, 'salida', 1, 'Apartado pedido #1002', '2026-06-30 17:30:00'),
(5, 3, 'entrada', 4, 'Orden de producción 3 terminada', '2026-07-17 17:30:00'),
(6, 3, 'salida', 1, 'Apartado pedido #1003', '2026-07-20 10:00:00'),
(7, 4, 'entrada', 6, 'Orden de producción 4 terminada', '2026-07-24 17:30:00'),
(8, 4, 'salida', 2, 'Apartado pedido #1004', '2026-07-27 10:00:00'),
(9, 5, 'entrada', 5, 'Orden de producción 5 terminada', '2026-08-14 17:30:00'),
(10, 5, 'salida', 1, 'Apartado pedido #1005', '2026-08-18 10:00:00'),
(11, 6, 'entrada', 8, 'Orden de producción 6 terminada', '2026-08-21 17:30:00'),
(12, 6, 'salida', 2, 'Apartado pedido #1006', '2026-08-25 10:00:00'),
(13, 7, 'entrada', 5, 'Orden de producción 7 terminada', '2026-09-04 17:30:00'),
(14, 7, 'salida', 1, 'Apartado pedido #1007', '2026-09-08 10:00:00'),
(15, 8, 'entrada', 8, 'Orden de producción 8 terminada', '2026-09-16 17:30:00'),
(16, 9, 'entrada', 6, 'Orden de producción 9 terminada', '2026-09-25 17:30:00'),
(17, 8, 'salida', 2, 'Apartado pedido #1008', '2026-09-26 10:00:00'),
(18, 9, 'salida', 1, 'Apartado pedido #1008', '2026-09-26 10:00:00'),
(19, 10, 'entrada', 7, 'Orden de producción 10 terminada', '2026-10-09 17:30:00'),
(20, 10, 'salida', 2, 'Apartado pedido #1009', '2026-10-12 10:00:00'),
(21, 1, 'entrada', 4, 'Orden de producción 11 terminada', '2026-10-14 17:30:00'),
(22, 1, 'salida', 2, 'Apartado pedido #1010', '2026-10-26 10:00:00'),
(23, 2, 'salida', 1, 'Apartado pedido #1010', '2026-10-26 10:00:00'),
(24, 2, 'entrada', 4, 'Orden de producción 12 terminada', '2026-10-30 17:30:00'),
(25, 5, 'salida', 4, 'Apartado pedido #1011', '2026-11-12 10:00:00'),
(26, 3, 'salida', 3, 'Apartado pedido #1012', '2026-11-20 10:00:00'),
(27, 6, 'salida', 1, 'Apartado pedido #1013', '2026-11-28 05:52:58');

-- --------------------------------------------------------

--
-- Table structure for table `movimientos_materia_prima`
--

CREATE TABLE `movimientos_materia_prima` (
  `id` int NOT NULL,
  `materia_id` int NOT NULL,
  `tipo` enum('entrada','salida') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `cantidad` decimal(14,6) NOT NULL,
  `motivo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `movimientos_materia_prima`
--

INSERT INTO `movimientos_materia_prima` (`id`, `materia_id`, `tipo`, `cantidad`, `motivo`, `fecha`) VALUES
(1, 1, 'entrada', 30.000000, 'Compra 1', '2026-06-01 07:30:00'),
(2, 2, 'entrada', 20.000000, 'Compra 2', '2026-06-01 07:30:00'),
(3, 3, 'entrada', 10.000000, 'Compra 3', '2026-06-01 07:30:00'),
(4, 5, 'entrada', 40.000000, 'Compra 4', '2026-06-02 07:30:00'),
(5, 6, 'entrada', 60.000000, 'Compra 5', '2026-06-02 07:30:00'),
(6, 7, 'entrada', 40.000000, 'Compra 6', '2026-06-02 07:30:00'),
(7, 8, 'entrada', 20.000000, 'Compra 7', '2026-06-02 07:30:00'),
(8, 9, 'entrada', 10.000000, 'Compra 8', '2026-06-03 07:30:00'),
(9, 10, 'entrada', 20.000000, 'Compra 9', '2026-06-03 07:30:00'),
(10, 11, 'entrada', 30.000000, 'Compra 10', '2026-06-03 07:30:00'),
(11, 12, 'entrada', 20.000000, 'Compra 11', '2026-06-03 07:30:00'),
(12, 13, 'entrada', 84.000000, 'Compra 12', '2026-06-03 07:30:00'),
(13, 14, 'entrada', 2800.000000, 'Compra 13', '2026-06-03 07:30:00'),
(14, 15, 'entrada', 200.000000, 'Compra 14', '2026-06-03 07:30:00'),
(15, 16, 'entrada', 150.000000, 'Compra 15', '2026-06-03 07:30:00'),
(16, 17, 'entrada', 1000.000000, 'Compra 16', '2026-06-03 07:30:00'),
(17, 4, 'entrada', 600.000000, 'Compra 17', '2026-06-04 07:30:00'),
(18, 21, 'entrada', 36.000000, 'Compra 18', '2026-06-04 07:30:00'),
(19, 22, 'entrada', 125.000000, 'Compra 19', '2026-06-04 07:30:00'),
(20, 23, 'entrada', 8.000000, 'Compra 20', '2026-06-04 07:30:00'),
(21, 18, 'entrada', 240.000000, 'Compra 21', '2026-06-05 07:30:00'),
(22, 19, 'entrada', 30.000000, 'Compra 22', '2026-06-05 07:30:00'),
(23, 20, 'entrada', 50.000000, 'Compra 23', '2026-06-05 07:30:00'),
(24, 24, 'entrada', 150.000000, 'Compra 24', '2026-06-05 07:30:00'),
(25, 25, 'entrada', 350.000000, 'Compra 25', '2026-06-05 07:30:00'),
(26, 26, 'entrada', 100.000000, 'Compra 26', '2026-06-05 07:30:00'),
(27, 27, 'entrada', 200.000000, 'Compra 27', '2026-06-05 07:30:00'),
(28, 1, 'salida', 9.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(29, 4, 'salida', 72.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(30, 6, 'salida', 6.000000, 'Orden de producción 1: 6 unidad(es) completa(s)', '2026-06-05 08:00:00'),
(31, 7, 'salida', 8.000000, 'Orden de producción 1: 8 unidad(es) completa(s)', '2026-06-05 08:00:00'),
(32, 14, 'salida', 288.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(33, 15, 'salida', 48.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(34, 16, 'salida', 36.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(35, 17, 'salida', 96.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(36, 18, 'salida', 24.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(37, 20, 'salida', 12.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(38, 21, 'salida', 4.800000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(39, 22, 'salida', 18.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(40, 23, 'salida', 0.900000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(41, 24, 'salida', 18.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(42, 25, 'salida', 48.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(43, 26, 'salida', 12.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(44, 27, 'salida', 18.000000, 'Orden de producción 1', '2026-06-05 08:00:00'),
(45, 1, 'salida', 10.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(46, 3, 'salida', 2.500000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(47, 4, 'salida', 110.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(48, 5, 'salida', 7.000000, 'Orden de producción 2: 7 unidad(es) completa(s)', '2026-06-12 08:00:00'),
(49, 11, 'salida', 25.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(50, 13, 'salida', 50.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(51, 14, 'salida', 480.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(52, 17, 'salida', 120.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(53, 18, 'salida', 20.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(54, 19, 'salida', 5.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(55, 21, 'salida', 5.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(56, 22, 'salida', 20.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(57, 23, 'salida', 1.250000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(58, 24, 'salida', 17.500000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(59, 25, 'salida', 40.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(60, 26, 'salida', 15.000000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(61, 27, 'salida', 17.500000, 'Orden de producción 2', '2026-06-12 08:00:00'),
(62, 2, 'salida', 4.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(63, 4, 'salida', 32.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(64, 6, 'salida', 48.000000, 'Orden de producción 3: 48 unidad(es) completa(s)', '2026-07-03 08:00:00'),
(65, 8, 'salida', 10.950820, 'Orden de producción 3', '2026-07-03 08:00:00'),
(66, 14, 'salida', 288.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(67, 15, 'salida', 48.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(68, 16, 'salida', 24.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(69, 17, 'salida', 96.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(70, 18, 'salida', 24.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(71, 21, 'salida', 3.600000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(72, 22, 'salida', 12.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(73, 23, 'salida', 0.800000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(74, 24, 'salida', 16.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(75, 25, 'salida', 32.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(76, 26, 'salida', 8.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(77, 27, 'salida', 16.000000, 'Orden de producción 3', '2026-07-03 08:00:00'),
(78, 2, 'salida', 9.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(79, 3, 'salida', 3.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(80, 4, 'salida', 84.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(81, 5, 'salida', 8.000000, 'Orden de producción 4: 8 unidad(es) completa(s)', '2026-07-10 08:00:00'),
(82, 7, 'salida', 1.000000, 'Orden de producción 4: 1 unidad(es) completa(s)', '2026-07-10 08:00:00'),
(83, 14, 'salida', 384.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(84, 15, 'salida', 48.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(85, 16, 'salida', 24.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(86, 17, 'salida', 96.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(87, 18, 'salida', 24.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(88, 19, 'salida', 6.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(89, 21, 'salida', 5.400000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(90, 22, 'salida', 18.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(91, 23, 'salida', 0.900000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(92, 24, 'salida', 15.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(93, 25, 'salida', 48.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(94, 26, 'salida', 12.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(95, 27, 'salida', 18.000000, 'Orden de producción 4', '2026-07-10 08:00:00'),
(96, 1, 'salida', 5.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(97, 4, 'salida', 50.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(98, 7, 'salida', 6.000000, 'Orden de producción 5: 6 unidad(es) completa(s)', '2026-07-31 08:00:00'),
(99, 14, 'salida', 200.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(100, 15, 'salida', 40.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(101, 16, 'salida', 20.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(102, 17, 'salida', 80.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(103, 18, 'salida', 20.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(104, 21, 'salida', 3.500000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(105, 22, 'salida', 10.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(106, 23, 'salida', 0.750000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(107, 24, 'salida', 15.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(108, 25, 'salida', 40.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(109, 26, 'salida', 10.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(110, 27, 'salida', 15.000000, 'Orden de producción 5', '2026-07-31 08:00:00'),
(111, 1, 'salida', 4.800000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(112, 3, 'salida', 2.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(113, 4, 'salida', 48.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(114, 7, 'salida', 2.000000, 'Orden de producción 6: 2 unidad(es) completa(s)', '2026-08-07 08:00:00'),
(115, 10, 'salida', 16.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(116, 13, 'salida', 16.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(117, 14, 'salida', 384.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(118, 17, 'salida', 96.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(119, 18, 'salida', 32.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(120, 21, 'salida', 2.800000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(121, 22, 'salida', 8.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(122, 23, 'salida', 0.800000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(123, 24, 'salida', 12.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(124, 25, 'salida', 32.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(125, 26, 'salida', 8.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(126, 27, 'salida', 12.000000, 'Orden de producción 6', '2026-08-07 08:00:00'),
(127, 2, 'salida', 7.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(128, 3, 'salida', 1.500000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(129, 4, 'salida', 60.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(130, 7, 'salida', 2.000000, 'Orden de producción 7: 2 unidad(es) completa(s)', '2026-08-21 08:00:00'),
(131, 12, 'salida', 20.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(132, 13, 'salida', 10.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(133, 14, 'salida', 280.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(134, 17, 'salida', 80.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(135, 18, 'salida', 25.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(136, 19, 'salida', 5.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(137, 20, 'salida', 10.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(138, 21, 'salida', 4.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(139, 22, 'salida', 15.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(140, 23, 'salida', 0.750000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(141, 24, 'salida', 15.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(142, 25, 'salida', 40.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(143, 26, 'salida', 10.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(144, 27, 'salida', 15.000000, 'Orden de producción 7', '2026-08-21 08:00:00'),
(145, 10, 'entrada', 10.000000, 'Compra 28', '2026-08-26 07:30:00'),
(146, 11, 'entrada', 40.000000, 'Compra 29', '2026-08-26 07:30:00'),
(147, 12, 'entrada', 20.000000, 'Compra 30', '2026-08-26 07:30:00'),
(148, 13, 'entrada', 72.000000, 'Compra 31', '2026-08-26 07:30:00'),
(149, 1, 'entrada', 50.000000, 'Compra 32', '2026-09-02 07:30:00'),
(150, 2, 'entrada', 30.000000, 'Compra 33', '2026-09-02 07:30:00'),
(151, 3, 'entrada', 10.000000, 'Compra 34', '2026-09-02 07:30:00'),
(152, 1, 'salida', 6.400000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(153, 4, 'salida', 56.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(154, 5, 'salida', 8.000000, 'Orden de producción 8: 8 unidad(es) completa(s)', '2026-09-04 08:00:00'),
(155, 7, 'salida', 5.000000, 'Orden de producción 8: 5 unidad(es) completa(s)', '2026-09-04 08:00:00'),
(156, 14, 'salida', 256.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(157, 17, 'salida', 96.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(158, 18, 'salida', 32.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(159, 21, 'salida', 4.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(160, 22, 'salida', 16.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(161, 23, 'salida', 0.800000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(162, 24, 'salida', 16.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(163, 25, 'salida', 32.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(164, 26, 'salida', 12.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(165, 27, 'salida', 16.000000, 'Orden de producción 8', '2026-09-04 08:00:00'),
(166, 6, 'entrada', 60.000000, 'Compra 35', '2026-09-08 07:30:00'),
(167, 7, 'entrada', 40.000000, 'Compra 36', '2026-09-08 07:30:00'),
(168, 8, 'entrada', 10.000000, 'Compra 37', '2026-09-08 07:30:00'),
(169, 21, 'entrada', 20.000000, 'Compra 38', '2026-09-10 07:30:00'),
(170, 22, 'entrada', 150.000000, 'Compra 39', '2026-09-10 07:30:00'),
(171, 23, 'entrada', 8.000000, 'Compra 40', '2026-09-10 07:30:00'),
(172, 1, 'salida', 4.200000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(173, 3, 'salida', 1.200000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(174, 4, 'salida', 42.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(175, 7, 'salida', 8.000000, 'Orden de producción 9: 8 unidad(es) completa(s)', '2026-09-11 08:00:00'),
(176, 9, 'salida', 6.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(177, 13, 'salida', 6.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(178, 14, 'salida', 216.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(179, 17, 'salida', 72.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(180, 18, 'salida', 24.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(181, 19, 'salida', 6.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(182, 20, 'salida', 6.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(183, 21, 'salida', 2.700000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(184, 22, 'salida', 12.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(185, 23, 'salida', 0.600000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(186, 24, 'salida', 12.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(187, 25, 'salida', 24.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(188, 26, 'salida', 9.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(189, 27, 'salida', 12.000000, 'Orden de producción 9', '2026-09-11 08:00:00'),
(190, 24, 'entrada', 150.000000, 'Compra 41', '2026-09-12 07:30:00'),
(191, 25, 'entrada', 500.000000, 'Compra 42', '2026-09-12 07:30:00'),
(192, 26, 'entrada', 100.000000, 'Compra 43', '2026-09-12 07:30:00'),
(193, 27, 'entrada', 100.000000, 'Compra 44', '2026-09-12 07:30:00'),
(194, 14, 'entrada', 2600.000000, 'Compra 45', '2026-09-15 07:30:00'),
(195, 15, 'entrada', 300.000000, 'Compra 46', '2026-09-15 07:30:00'),
(196, 16, 'entrada', 50.000000, 'Compra 47', '2026-09-15 07:30:00'),
(197, 17, 'entrada', 1000.000000, 'Compra 48', '2026-09-15 07:30:00'),
(198, 18, 'entrada', 360.000000, 'Compra 49', '2026-09-17 07:30:00'),
(199, 19, 'entrada', 10.000000, 'Compra 50', '2026-09-17 07:30:00'),
(200, 4, 'entrada', 600.000000, 'Compra 51', '2026-09-22 07:30:00'),
(201, 2, 'salida', 7.700000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(202, 3, 'salida', 2.800000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(203, 4, 'salida', 77.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(204, 5, 'salida', 8.000000, 'Orden de producción 10: 8 unidad(es) completa(s)', '2026-09-25 08:00:00'),
(205, 7, 'salida', 28.000000, 'Orden de producción 10: 28 unidad(es) completa(s)', '2026-09-25 08:00:00'),
(206, 14, 'salida', 420.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(207, 15, 'salida', 56.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(208, 16, 'salida', 28.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(209, 17, 'salida', 112.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(210, 18, 'salida', 28.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(211, 19, 'salida', 7.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(212, 21, 'salida', 4.200000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(213, 22, 'salida', 14.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(214, 23, 'salida', 1.050000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(215, 24, 'salida', 17.500000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(216, 25, 'salida', 56.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(217, 26, 'salida', 14.000000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(218, 27, 'salida', 17.500000, 'Orden de producción 10', '2026-09-25 08:00:00'),
(219, 1, 'salida', 6.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(220, 4, 'salida', 48.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(221, 6, 'salida', 4.000000, 'Orden de producción 11: 4 unidad(es) completa(s)', '2026-10-02 08:00:00'),
(222, 14, 'salida', 192.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(223, 15, 'salida', 32.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(224, 16, 'salida', 24.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(225, 17, 'salida', 64.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(226, 18, 'salida', 16.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(227, 20, 'salida', 8.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(228, 21, 'salida', 3.200000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(229, 22, 'salida', 12.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(230, 23, 'salida', 0.600000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(231, 24, 'salida', 12.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(232, 25, 'salida', 32.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(233, 26, 'salida', 8.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(234, 27, 'salida', 12.000000, 'Orden de producción 11', '2026-10-02 08:00:00'),
(235, 1, 'salida', 8.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(236, 3, 'salida', 2.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(237, 4, 'salida', 88.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(238, 5, 'salida', 5.000000, 'Orden de producción 12: 5 unidad(es) completa(s)', '2026-10-16 08:00:00'),
(239, 11, 'salida', 20.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(240, 13, 'salida', 40.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(241, 14, 'salida', 384.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(242, 17, 'salida', 96.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(243, 18, 'salida', 16.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(244, 19, 'salida', 4.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(245, 21, 'salida', 4.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(246, 22, 'salida', 16.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(247, 23, 'salida', 1.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(248, 24, 'salida', 14.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(249, 25, 'salida', 32.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(250, 26, 'salida', 12.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(251, 27, 'salida', 14.000000, 'Orden de producción 12', '2026-10-16 08:00:00'),
(252, 1, 'salida', 5.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(253, 4, 'salida', 50.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(254, 7, 'salida', 3.000000, 'Orden de producción 13: 3 unidad(es) completa(s)', '2026-11-06 08:00:00'),
(255, 14, 'salida', 200.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(256, 15, 'salida', 40.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(257, 16, 'salida', 20.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(258, 17, 'salida', 80.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(259, 18, 'salida', 20.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(260, 21, 'salida', 3.500000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(261, 22, 'salida', 10.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(262, 23, 'salida', 0.750000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(263, 24, 'salida', 15.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(264, 25, 'salida', 40.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(265, 26, 'salida', 10.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(266, 27, 'salida', 15.000000, 'Orden de producción 13', '2026-11-06 08:00:00'),
(267, 1, 'salida', 3.600000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(268, 3, 'salida', 1.500000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(269, 4, 'salida', 36.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(270, 6, 'salida', 1.000000, 'Orden de producción 14: 1 unidad(es) completa(s)', '2026-11-13 08:00:00'),
(271, 7, 'salida', 1.000000, 'Orden de producción 14: 1 unidad(es) completa(s)', '2026-11-13 08:00:00'),
(272, 10, 'salida', 12.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(273, 13, 'salida', 12.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(274, 14, 'salida', 288.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(275, 17, 'salida', 72.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(276, 18, 'salida', 24.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(277, 21, 'salida', 2.100000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(278, 22, 'salida', 6.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(279, 23, 'salida', 0.600000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(280, 24, 'salida', 9.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(281, 25, 'salida', 24.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(282, 26, 'salida', 6.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(283, 27, 'salida', 9.000000, 'Orden de producción 14', '2026-11-13 08:00:00'),
(284, 2, 'salida', 3.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(285, 4, 'salida', 24.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(286, 6, 'salida', 35.000000, 'Orden de producción 15: 35 unidad(es) completa(s)', '2026-11-20 08:00:00'),
(287, 8, 'salida', 8.213115, 'Orden de producción 15', '2026-11-20 08:00:00'),
(288, 14, 'salida', 216.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(289, 15, 'salida', 36.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(290, 16, 'salida', 18.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(291, 17, 'salida', 72.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(292, 18, 'salida', 18.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(293, 21, 'salida', 2.700000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(294, 22, 'salida', 9.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(295, 23, 'salida', 0.600000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(296, 24, 'salida', 12.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(297, 25, 'salida', 24.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(298, 26, 'salida', 6.000000, 'Orden de producción 15', '2026-11-20 08:00:00'),
(299, 27, 'salida', 12.000000, 'Orden de producción 15', '2026-11-20 08:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `ordenes_materiales`
--

CREATE TABLE `ordenes_materiales` (
  `orden_id` int NOT NULL,
  `materia_id` int NOT NULL,
  `cantidad` decimal(14,6) NOT NULL,
  `medido` tinyint(1) NOT NULL DEFAULT '0',
  `tablas` int NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `ordenes_materiales`
--

INSERT INTO `ordenes_materiales` (`orden_id`, `materia_id`, `cantidad`, `medido`, `tablas`) VALUES
(1, 1, 9.000000, 0, 0),
(1, 4, 72.000000, 0, 0),
(1, 6, 4.918032, 1, 6),
(1, 7, 7.180326, 1, 8),
(1, 14, 288.000000, 0, 0),
(1, 15, 48.000000, 0, 0),
(1, 16, 36.000000, 0, 0),
(1, 17, 96.000000, 0, 0),
(1, 18, 24.000000, 0, 0),
(1, 20, 12.000000, 0, 0),
(1, 21, 4.800000, 0, 0),
(1, 22, 18.000000, 0, 0),
(1, 23, 0.900000, 0, 0),
(1, 24, 18.000000, 0, 0),
(1, 25, 48.000000, 0, 0),
(1, 26, 12.000000, 0, 0),
(1, 27, 18.000000, 0, 0),
(2, 1, 10.000000, 0, 0),
(2, 3, 2.500000, 0, 0),
(2, 4, 110.000000, 0, 0),
(2, 5, 6.147540, 1, 7),
(2, 11, 25.000000, 0, 0),
(2, 13, 50.000000, 0, 0),
(2, 14, 480.000000, 0, 0),
(2, 17, 120.000000, 0, 0),
(2, 18, 20.000000, 0, 0),
(2, 19, 5.000000, 0, 0),
(2, 21, 5.000000, 0, 0),
(2, 22, 20.000000, 0, 0),
(2, 23, 1.250000, 0, 0),
(2, 24, 17.500000, 0, 0),
(2, 25, 40.000000, 0, 0),
(2, 26, 15.000000, 0, 0),
(2, 27, 17.500000, 0, 0),
(3, 2, 4.000000, 0, 0),
(3, 4, 32.000000, 0, 0),
(3, 6, 28.524592, 1, 48),
(3, 8, 10.950820, 0, 0),
(3, 14, 288.000000, 0, 0),
(3, 15, 48.000000, 0, 0),
(3, 16, 24.000000, 0, 0),
(3, 17, 96.000000, 0, 0),
(3, 18, 24.000000, 0, 0),
(3, 21, 3.600000, 0, 0),
(3, 22, 12.000000, 0, 0),
(3, 23, 0.800000, 0, 0),
(3, 24, 16.000000, 0, 0),
(3, 25, 32.000000, 0, 0),
(3, 26, 8.000000, 0, 0),
(3, 27, 16.000000, 0, 0),
(4, 2, 9.000000, 0, 0),
(4, 3, 3.000000, 0, 0),
(4, 4, 84.000000, 0, 0),
(4, 5, 7.573770, 1, 8),
(4, 7, 0.983604, 1, 1),
(4, 14, 384.000000, 0, 0),
(4, 15, 48.000000, 0, 0),
(4, 16, 24.000000, 0, 0),
(4, 17, 96.000000, 0, 0),
(4, 18, 24.000000, 0, 0),
(4, 19, 6.000000, 0, 0),
(4, 21, 5.400000, 0, 0),
(4, 22, 18.000000, 0, 0),
(4, 23, 0.900000, 0, 0),
(4, 24, 15.000000, 0, 0),
(4, 25, 48.000000, 0, 0),
(4, 26, 12.000000, 0, 0),
(4, 27, 18.000000, 0, 0),
(5, 1, 5.000000, 0, 0),
(5, 4, 50.000000, 0, 0),
(5, 6, 6.557375, 1, 0),
(5, 7, 5.983605, 1, 6),
(5, 14, 200.000000, 0, 0),
(5, 15, 40.000000, 0, 0),
(5, 16, 20.000000, 0, 0),
(5, 17, 80.000000, 0, 0),
(5, 18, 20.000000, 0, 0),
(5, 21, 3.500000, 0, 0),
(5, 22, 10.000000, 0, 0),
(5, 23, 0.750000, 0, 0),
(5, 24, 15.000000, 0, 0),
(5, 25, 40.000000, 0, 0),
(5, 26, 10.000000, 0, 0),
(5, 27, 15.000000, 0, 0),
(6, 1, 4.800000, 0, 0),
(6, 3, 2.000000, 0, 0),
(6, 4, 48.000000, 0, 0),
(6, 6, 2.491800, 1, 0),
(6, 7, 1.967216, 1, 2),
(6, 10, 16.000000, 0, 0),
(6, 13, 16.000000, 0, 0),
(6, 14, 384.000000, 0, 0),
(6, 17, 96.000000, 0, 0),
(6, 18, 32.000000, 0, 0),
(6, 21, 2.800000, 0, 0),
(6, 22, 8.000000, 0, 0),
(6, 23, 0.800000, 0, 0),
(6, 24, 12.000000, 0, 0),
(6, 25, 32.000000, 0, 0),
(6, 26, 8.000000, 0, 0),
(6, 27, 12.000000, 0, 0),
(7, 2, 7.000000, 0, 0),
(7, 3, 1.500000, 0, 0),
(7, 4, 60.000000, 0, 0),
(7, 7, 1.639345, 1, 2),
(7, 12, 20.000000, 0, 0),
(7, 13, 10.000000, 0, 0),
(7, 14, 280.000000, 0, 0),
(7, 17, 80.000000, 0, 0),
(7, 18, 25.000000, 0, 0),
(7, 19, 5.000000, 0, 0),
(7, 20, 10.000000, 0, 0),
(7, 21, 4.000000, 0, 0),
(7, 22, 15.000000, 0, 0),
(7, 23, 0.750000, 0, 0),
(7, 24, 15.000000, 0, 0),
(7, 25, 40.000000, 0, 0),
(7, 26, 10.000000, 0, 0),
(7, 27, 15.000000, 0, 0),
(8, 1, 6.400000, 0, 0),
(8, 4, 56.000000, 0, 0),
(8, 5, 6.557376, 1, 8),
(8, 7, 5.245904, 1, 5),
(8, 14, 256.000000, 0, 0),
(8, 17, 96.000000, 0, 0),
(8, 18, 32.000000, 0, 0),
(8, 21, 4.000000, 0, 0),
(8, 22, 16.000000, 0, 0),
(8, 23, 0.800000, 0, 0),
(8, 24, 16.000000, 0, 0),
(8, 25, 32.000000, 0, 0),
(8, 26, 12.000000, 0, 0),
(8, 27, 16.000000, 0, 0),
(9, 1, 4.200000, 0, 0),
(9, 3, 1.200000, 0, 0),
(9, 4, 42.000000, 0, 0),
(9, 7, 7.475412, 1, 8),
(9, 9, 6.000000, 0, 0),
(9, 13, 6.000000, 0, 0),
(9, 14, 216.000000, 0, 0),
(9, 17, 72.000000, 0, 0),
(9, 18, 24.000000, 0, 0),
(9, 19, 6.000000, 0, 0),
(9, 20, 6.000000, 0, 0),
(9, 21, 2.700000, 0, 0),
(9, 22, 12.000000, 0, 0),
(9, 23, 0.600000, 0, 0),
(9, 24, 12.000000, 0, 0),
(9, 25, 24.000000, 0, 0),
(9, 26, 9.000000, 0, 0),
(9, 27, 12.000000, 0, 0),
(10, 2, 7.700000, 0, 0),
(10, 3, 2.800000, 0, 0),
(10, 4, 77.000000, 0, 0),
(10, 5, 8.606556, 1, 8),
(10, 7, 18.934426, 1, 28),
(10, 14, 420.000000, 0, 0),
(10, 15, 56.000000, 0, 0),
(10, 16, 28.000000, 0, 0),
(10, 17, 112.000000, 0, 0),
(10, 18, 28.000000, 0, 0),
(10, 19, 7.000000, 0, 0),
(10, 21, 4.200000, 0, 0),
(10, 22, 14.000000, 0, 0),
(10, 23, 1.050000, 0, 0),
(10, 24, 17.500000, 0, 0),
(10, 25, 56.000000, 0, 0),
(10, 26, 14.000000, 0, 0),
(10, 27, 17.500000, 0, 0),
(11, 1, 6.000000, 0, 0),
(11, 4, 48.000000, 0, 0),
(11, 6, 3.278688, 1, 4),
(11, 7, 4.786884, 1, 0),
(11, 14, 192.000000, 0, 0),
(11, 15, 32.000000, 0, 0),
(11, 16, 24.000000, 0, 0),
(11, 17, 64.000000, 0, 0),
(11, 18, 16.000000, 0, 0),
(11, 20, 8.000000, 0, 0),
(11, 21, 3.200000, 0, 0),
(11, 22, 12.000000, 0, 0),
(11, 23, 0.600000, 0, 0),
(11, 24, 12.000000, 0, 0),
(11, 25, 32.000000, 0, 0),
(11, 26, 8.000000, 0, 0),
(11, 27, 12.000000, 0, 0),
(12, 1, 8.000000, 0, 0),
(12, 3, 2.000000, 0, 0),
(12, 4, 88.000000, 0, 0),
(12, 5, 4.918032, 1, 5),
(12, 11, 20.000000, 0, 0),
(12, 13, 40.000000, 0, 0),
(12, 14, 384.000000, 0, 0),
(12, 17, 96.000000, 0, 0),
(12, 18, 16.000000, 0, 0),
(12, 19, 4.000000, 0, 0),
(12, 21, 4.000000, 0, 0),
(12, 22, 16.000000, 0, 0),
(12, 23, 1.000000, 0, 0),
(12, 24, 14.000000, 0, 0),
(12, 25, 32.000000, 0, 0),
(12, 26, 12.000000, 0, 0),
(12, 27, 14.000000, 0, 0),
(13, 1, 5.000000, 0, 0),
(13, 4, 50.000000, 0, 0),
(13, 6, 6.557375, 1, 0),
(13, 7, 5.983605, 1, 3),
(13, 14, 200.000000, 0, 0),
(13, 15, 40.000000, 0, 0),
(13, 16, 20.000000, 0, 0),
(13, 17, 80.000000, 0, 0),
(13, 18, 20.000000, 0, 0),
(13, 21, 3.500000, 0, 0),
(13, 22, 10.000000, 0, 0),
(13, 23, 0.750000, 0, 0),
(13, 24, 15.000000, 0, 0),
(13, 25, 40.000000, 0, 0),
(13, 26, 10.000000, 0, 0),
(13, 27, 15.000000, 0, 0),
(14, 1, 3.600000, 0, 0),
(14, 3, 1.500000, 0, 0),
(14, 4, 36.000000, 0, 0),
(14, 6, 1.868850, 1, 1),
(14, 7, 1.475412, 1, 1),
(14, 10, 12.000000, 0, 0),
(14, 13, 12.000000, 0, 0),
(14, 14, 288.000000, 0, 0),
(14, 17, 72.000000, 0, 0),
(14, 18, 24.000000, 0, 0),
(14, 21, 2.100000, 0, 0),
(14, 22, 6.000000, 0, 0),
(14, 23, 0.600000, 0, 0),
(14, 24, 9.000000, 0, 0),
(14, 25, 24.000000, 0, 0),
(14, 26, 6.000000, 0, 0),
(14, 27, 9.000000, 0, 0),
(15, 2, 3.000000, 0, 0),
(15, 4, 24.000000, 0, 0),
(15, 6, 21.393444, 1, 35),
(15, 8, 8.213115, 0, 0),
(15, 14, 216.000000, 0, 0),
(15, 15, 36.000000, 0, 0),
(15, 16, 18.000000, 0, 0),
(15, 17, 72.000000, 0, 0),
(15, 18, 18.000000, 0, 0),
(15, 21, 2.700000, 0, 0),
(15, 22, 9.000000, 0, 0),
(15, 23, 0.600000, 0, 0),
(15, 24, 12.000000, 0, 0),
(15, 25, 24.000000, 0, 0),
(15, 26, 6.000000, 0, 0),
(15, 27, 12.000000, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `ordenes_produccion`
--

CREATE TABLE `ordenes_produccion` (
  `id` int NOT NULL,
  `producto_id` int NOT NULL,
  `piezas` int NOT NULL,
  `etapa` enum('por_iniciar','en_proceso','terminado') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'por_iniciar',
  `fecha_inicio` date DEFAULT NULL,
  `fecha_fin` date DEFAULT NULL,
  `creado_en` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `ordenes_produccion`
--

INSERT INTO `ordenes_produccion` (`id`, `producto_id`, `piezas`, `etapa`, `fecha_inicio`, `fecha_fin`, `creado_en`) VALUES
(1, 1, 6, 'terminado', '2026-06-08', '2026-06-19', '2026-06-05 08:00:00'),
(2, 2, 5, 'terminado', '2026-06-15', '2026-06-30', '2026-06-12 08:00:00'),
(3, 3, 4, 'terminado', '2026-07-06', '2026-07-17', '2026-07-03 08:00:00'),
(4, 4, 6, 'terminado', '2026-07-13', '2026-07-24', '2026-07-10 08:00:00'),
(5, 5, 5, 'terminado', '2026-08-03', '2026-08-14', '2026-07-31 08:00:00'),
(6, 6, 8, 'terminado', '2026-08-10', '2026-08-21', '2026-08-07 08:00:00'),
(7, 7, 5, 'terminado', '2026-08-24', '2026-09-04', '2026-08-21 08:00:00'),
(8, 8, 8, 'terminado', '2026-09-07', '2026-09-16', '2026-09-04 08:00:00'),
(9, 9, 6, 'terminado', '2026-09-14', '2026-09-25', '2026-09-11 08:00:00'),
(10, 10, 7, 'terminado', '2026-09-28', '2026-10-09', '2026-09-25 08:00:00'),
(11, 1, 4, 'terminado', '2026-10-05', '2026-10-14', '2026-10-02 08:00:00'),
(12, 2, 4, 'terminado', '2026-10-19', '2026-10-30', '2026-10-16 08:00:00'),
(13, 5, 5, 'en_proceso', '2026-11-09', NULL, '2026-11-06 08:00:00'),
(14, 6, 6, 'en_proceso', '2026-11-16', NULL, '2026-11-13 08:00:00'),
(15, 3, 3, 'por_iniciar', NULL, NULL, '2026-11-20 08:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `orden_empleados`
--

CREATE TABLE `orden_empleados` (
  `orden_id` int NOT NULL,
  `empleado_id` int NOT NULL,
  `asignado_en` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `orden_empleados`
--

INSERT INTO `orden_empleados` (`orden_id`, `empleado_id`, `asignado_en`) VALUES
(1, 1, '2026-06-08 07:45:00'),
(1, 2, '2026-06-08 07:45:00'),
(1, 4, '2026-06-08 07:45:00'),
(2, 1, '2026-06-15 07:45:00'),
(2, 4, '2026-06-15 07:45:00'),
(2, 5, '2026-06-15 07:45:00'),
(3, 3, '2026-07-06 07:45:00'),
(3, 5, '2026-07-06 07:45:00'),
(4, 2, '2026-07-13 07:45:00'),
(4, 4, '2026-07-13 07:45:00'),
(4, 5, '2026-07-13 07:45:00'),
(5, 1, '2026-08-03 07:45:00'),
(5, 3, '2026-08-03 07:45:00'),
(5, 4, '2026-08-03 07:45:00'),
(6, 2, '2026-08-10 07:45:00'),
(6, 5, '2026-08-10 07:45:00'),
(7, 1, '2026-08-24 07:45:00'),
(7, 3, '2026-08-24 07:45:00'),
(7, 4, '2026-08-24 07:45:00'),
(8, 2, '2026-09-07 07:45:00'),
(8, 5, '2026-09-07 07:45:00'),
(9, 1, '2026-09-14 07:45:00'),
(9, 3, '2026-09-14 07:45:00'),
(10, 2, '2026-09-28 07:45:00'),
(10, 4, '2026-09-28 07:45:00'),
(10, 5, '2026-09-28 07:45:00'),
(11, 1, '2026-10-05 07:45:00'),
(11, 2, '2026-10-05 07:45:00'),
(11, 4, '2026-10-05 07:45:00'),
(12, 3, '2026-10-19 07:45:00'),
(12, 4, '2026-10-19 07:45:00'),
(12, 5, '2026-10-19 07:45:00'),
(13, 1, '2026-11-09 07:45:00'),
(13, 3, '2026-11-09 07:45:00'),
(13, 7, '2026-11-09 07:45:00'),
(14, 2, '2026-11-16 07:45:00'),
(14, 5, '2026-11-16 07:45:00'),
(14, 7, '2026-11-16 07:45:00'),
(15, 5, '2026-11-23 07:45:00');

-- --------------------------------------------------------

--
-- Table structure for table `pagos`
--

CREATE TABLE `pagos` (
  `id` int NOT NULL,
  `pedido_id` int NOT NULL,
  `monto` decimal(12,2) NOT NULL,
  `metodo` enum('tarjeta','transferencia','efectivo') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('pendiente','confirmado','rechazado') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `fecha` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `pagos`
--

INSERT INTO `pagos` (`id`, `pedido_id`, `monto`, `metodo`, `estado`, `fecha`) VALUES
(1, 1, 4050.00, 'tarjeta', 'confirmado', '2026-06-24'),
(2, 2, 4700.00, 'transferencia', 'confirmado', '2026-06-28'),
(3, 3, 6100.00, 'tarjeta', 'confirmado', '2026-07-20'),
(4, 4, 6175.00, 'tarjeta', 'rechazado', '2026-07-27'),
(5, 4, 6175.00, 'transferencia', 'confirmado', '2026-07-28'),
(6, 5, 4200.00, 'transferencia', 'confirmado', '2026-08-18'),
(7, 5, 4200.00, 'efectivo', 'confirmado', '2026-08-26'),
(8, 6, 4085.00, 'transferencia', 'confirmado', '2026-08-25'),
(9, 7, 4950.00, 'tarjeta', 'confirmado', '2026-09-08'),
(10, 8, 7780.50, 'transferencia', 'confirmado', '2026-09-26'),
(11, 9, 6105.00, 'tarjeta', 'confirmado', '2026-10-12'),
(12, 10, 11685.00, 'transferencia', 'confirmado', '2026-10-27'),
(13, 11, 22515.00, 'transferencia', 'confirmado', '2026-11-13'),
(14, 12, 16460.00, 'transferencia', 'pendiente', '2026-11-20'),
(15, 13, 7362.50, 'tarjeta', 'confirmado', '2026-11-27'),
(16, 14, 5600.00, 'tarjeta', 'confirmado', '2026-11-27'),
(17, 15, 5600.00, 'tarjeta', 'confirmado', '2026-11-28'),
(18, 16, 5600.00, 'tarjeta', 'confirmado', '2026-11-28'),
(19, 17, 5600.00, 'tarjeta', 'confirmado', '2026-11-28');

-- --------------------------------------------------------

--
-- Table structure for table `pedidos`
--

CREATE TABLE `pedidos` (
  `id` int NOT NULL,
  `folio` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cliente_id` int NOT NULL,
  `armado_opcional` tinyint(1) NOT NULL DEFAULT '0',
  `fecha_pedido` date NOT NULL,
  `fecha_entrega` date DEFAULT NULL,
  `direccion_entrega` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `subtotal` decimal(12,2) NOT NULL DEFAULT '0.00',
  `descuento` decimal(12,2) NOT NULL DEFAULT '0.00',
  `costo_armado` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `estado` enum('pendiente','en_produccion','pagado','enviado','entregado') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `creado_en` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `pedidos`
--

INSERT INTO `pedidos` (`id`, `folio`, `cliente_id`, `armado_opcional`, `fecha_pedido`, `fecha_entrega`, `direccion_entrega`, `subtotal`, `descuento`, `costo_armado`, `total`, `estado`, `creado_en`) VALUES
(1, '#1001', 1, 0, '2026-06-24', '2026-07-02', 'Blvd. Hidalgo 1450, Col. Jardines del Moral, León, Gto.', 4050.00, 0.00, 0.00, 4050.00, 'entregado', '2026-06-24 10:00:00'),
(2, '#1002', 2, 1, '2026-06-28', '2026-07-06', 'Av. Vallarta 3820, Col. Vallarta Poniente, Guadalajara, Jal.', 4200.00, 0.00, 500.00, 4700.00, 'entregado', '2026-06-28 10:00:00'),
(3, '#1003', 3, 1, '2026-07-20', '2026-07-28', 'Calle Corregidora 214, Col. Centro, Querétaro, Qro.', 5600.00, 0.00, 500.00, 6100.00, 'entregado', '2026-07-20 10:00:00'),
(4, '#1004', 4, 0, '2026-07-27', '2026-08-04', 'Av. Insurgentes Sur 1602, Col. Crédito Constructor, Ciudad de México', 6500.00, 325.00, 0.00, 6175.00, 'entregado', '2026-07-27 10:00:00'),
(5, '#1005', 5, 1, '2026-08-18', '2026-08-26', 'Calle Río Pánuco 305, Col. del Valle, San Pedro Garza García, N.L.', 7900.00, 0.00, 500.00, 8400.00, 'entregado', '2026-08-18 10:00:00'),
(6, '#1006', 6, 0, '2026-08-25', '2026-09-01', 'Calle 5 de Mayo 78, Col. Centro, Puebla, Pue.', 4300.00, 215.00, 0.00, 4085.00, 'entregado', '2026-08-25 10:00:00'),
(7, '#1007', 7, 1, '2026-09-08', '2026-09-18', 'Calle Allende 412, Col. Centro, Irapuato, Gto.', 4450.00, 0.00, 500.00, 4950.00, 'entregado', '2026-09-08 10:00:00'),
(8, '#1008', 8, 0, '2026-09-26', '2026-10-02', 'Av. Constituyentes 960, Col. Residencial, Celaya, Gto.', 8190.00, 409.50, 0.00, 7780.50, 'entregado', '2026-09-26 10:00:00'),
(9, '#1009', 9, 1, '2026-10-12', '2026-10-23', 'Calle Mirador 45, Col. Lomas del Campestre, Aguascalientes, Ags.', 5900.00, 295.00, 500.00, 6105.00, 'enviado', '2026-10-12 10:00:00'),
(10, '#1010', 10, 0, '2026-10-26', '2026-11-30', 'Calle Hernández Macías 77, Col. Centro, San Miguel de Allende, Gto.', 12300.00, 615.00, 0.00, 11685.00, 'pagado', '2026-10-26 10:00:00'),
(11, '#1011', 11, 0, '2026-11-12', '2026-12-10', 'Carretera Silao-Guanajuato km 8.5, Silao, Gto.', 47400.00, 2370.00, 0.00, 45030.00, 'en_produccion', '2026-11-12 10:00:00'),
(12, '#1012', 12, 1, '2026-11-20', '2026-12-18', 'Calle Madero Poniente 1120, Col. Centro, Morelia, Mich.', 16800.00, 840.00, 500.00, 16460.00, 'pendiente', '2026-11-20 10:00:00'),
(13, '#1013', 13, 0, '2026-11-27', '2026-11-28', 'las joyas casa, Col. las joyas, leon, gto, C.P. 37544', 7750.00, 387.50, 0.00, 7362.50, 'en_produccion', '2026-11-28 05:52:58'),
(14, '#1014', 13, 0, '2026-11-27', '2026-12-05', 'heroes de saltillo 232a, Col. heroes de leon, leon, gto, C.P. 37544', 5600.00, 0.00, 0.00, 5600.00, 'en_produccion', '2026-11-28 05:58:10'),
(15, '#1015', 13, 0, '2026-11-28', '2026-11-30', 'heroes de saltillo 232a, Col. heroes de leon, leon, gto, C.P. 37544', 5600.00, 0.00, 0.00, 5600.00, 'en_produccion', '2026-11-28 06:00:43'),
(16, '#1016', 13, 0, '2026-11-28', '2026-11-30', 'heroes de saltillo 232a, Col. heroes de leon, leon, gto, C.P. 37544', 5600.00, 0.00, 0.00, 5600.00, 'en_produccion', '2026-11-28 06:01:58'),
(17, '#1017', 13, 0, '2026-11-28', NULL, 'heroes de saltillo 232a, Col. heroes de leon, leon, gto, C.P. 37544', 5600.00, 0.00, 0.00, 5600.00, 'en_produccion', '2026-11-28 06:51:23');

-- --------------------------------------------------------

--
-- Table structure for table `pedido_detalles`
--

CREATE TABLE `pedido_detalles` (
  `id` int NOT NULL,
  `pedido_id` int NOT NULL,
  `producto_id` int NOT NULL,
  `cantidad` int NOT NULL,
  `cantidad_apartada` int NOT NULL DEFAULT '0',
  `precio_unitario` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `pedido_detalles`
--

INSERT INTO `pedido_detalles` (`id`, `pedido_id`, `producto_id`, `cantidad`, `cantidad_apartada`, `precio_unitario`) VALUES
(1, 1, 1, 1, 1, 4050.00),
(2, 2, 2, 1, 1, 4200.00),
(3, 3, 3, 1, 1, 5600.00),
(4, 4, 4, 2, 2, 3250.00),
(5, 5, 5, 1, 1, 7900.00),
(6, 6, 6, 2, 2, 2150.00),
(7, 7, 7, 1, 1, 4450.00),
(8, 8, 8, 2, 2, 2650.00),
(9, 8, 9, 1, 1, 2890.00),
(10, 9, 10, 2, 2, 2950.00),
(11, 10, 1, 2, 2, 4050.00),
(12, 10, 2, 1, 1, 4200.00),
(13, 11, 5, 6, 4, 7900.00),
(14, 12, 3, 3, 3, 5600.00),
(15, 13, 3, 1, 0, 5600.00),
(16, 13, 6, 1, 1, 2150.00),
(17, 14, 3, 1, 0, 5600.00),
(18, 15, 3, 1, 0, 5600.00),
(19, 16, 3, 1, 0, 5600.00),
(20, 17, 3, 1, 0, 5600.00);

-- --------------------------------------------------------

--
-- Table structure for table `productos`
--

CREATE TABLE `productos` (
  `id` int NOT NULL,
  `sku` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nombre` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `foto_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `medidas` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `largo_m` decimal(8,3) DEFAULT NULL,
  `ancho_m` decimal(8,3) DEFAULT NULL,
  `alto_m` decimal(8,3) DEFAULT NULL,
  `peso_kg` decimal(6,2) DEFAULT NULL,
  `carga_maxima` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tiempo_armado_min` int DEFAULT NULL,
  `garantia_meses` int NOT NULL DEFAULT '12',
  `precio_base` decimal(10,2) NOT NULL,
  `stock` int NOT NULL DEFAULT '0',
  `stock_minimo` int NOT NULL DEFAULT '0',
  `activo` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `productos`
--

INSERT INTO `productos` (`id`, `sku`, `nombre`, `foto_url`, `descripcion`, `medidas`, `largo_m`, `ancho_m`, `alto_m`, `peso_kg`, `carga_maxima`, `tiempo_armado_min`, `garantia_meses`, `precio_base`, `stock`, `stock_minimo`, `activo`) VALUES
(1, 'MU-001', 'Escritorio esquinero', 'fotos/producto_1_f7a18ad4.jpeg', 'Escritorio en L de estilo vintage con superficie amplia de MDF de 18 mm, patas de pino torneadas y barniz de alta resistencia. Ideal para home office. Garantía comercial de 12 meses.', '1.42 × 1 × 0.75 m', 1.420, 1.000, 0.750, 38.00, '80 kg sobre la superficie', 45, 12, 4050.00, 7, 3, 1),
(2, 'MU-002', 'Cómoda de 5 cajones', 'fotos/producto_2_eaa26071.jpeg', 'Cómoda de cinco cajones con correderas metálicas de extensión completa, tiradores vintage de latón y fondo de MDF delgado. Garantía comercial de 12 meses.', '0.8 × 0.45 × 1.1 m', 0.800, 0.450, 1.100, 45.00, '100 kg en la cubierta; 10 kg por cajón', 60, 12, 4200.00, 7, 4, 1),
(3, 'MU-003', 'Base de cama matrimonial', 'fotos/producto_3_9a72b8ae.jpeg', 'Base de cama matrimonial con largueros de pino, travesaños de refuerzo y tablillas para colchón sin necesidad de box. Garantía comercial de 12 meses.', '1.45 × 2 × 0.95 m', 1.450, 2.000, 0.950, 40.00, '300 kg distribuidos', 50, 12, 5600.00, 0, 3, 1),
(4, 'MU-004', 'Estantería modular', 'fotos/producto_4_eba9b544.jpeg', 'Estantería modular de aglomerado melaminizado con zócalo, molduras de pino y repisas ajustables. Garantía comercial de 12 meses.', '0.77 × 0.39 × 1.47 m', 0.770, 0.390, 1.470, 30.00, '20 kg por repisa', 40, 12, 3250.00, 4, 5, 1),
(5, 'MU-005', 'Mesa de comedor de 4 plazas', 'fotos/producto_5_48012cad.jpeg', 'Mesa de comedor para cuatro personas con cubierta de MDF de 18 mm, faldones de pino y patas torneadas estilo vintage. Garantía comercial de 12 meses.', '1.2 × 0.75 × 0.75 m', 1.200, 0.750, 0.750, 28.00, '120 kg sobre la cubierta', 35, 12, 7900.00, 0, 3, 1),
(6, 'MU-006', 'Buró vintage de 2 cajones', 'fotos/producto_6_3c4c18fc.jpeg', 'Buró de dos cajones con frentes de pino, correderas de 30 cm y tiradores de latón envejecido. Garantía comercial de 12 meses.', '0.45 × 0.38 × 0.55 m', 0.450, 0.380, 0.550, 14.00, '15 kg en la cubierta', 30, 12, 2150.00, 5, 8, 1),
(7, 'MU-007', 'Mueble para TV / Credenza baja', 'fotos/producto_7_2fb04afe.jpeg', 'Credenza baja para televisión con puertas de bisagra, pasacables y patas de pino de 16 cm. Garantía comercial de 12 meses.', '1.35 × 0.4 × 0.52 m', 1.350, 0.400, 0.520, 32.00, '50 kg sobre la cubierta', 40, 12, 4450.00, 4, 3, 1),
(8, 'MU-008', 'Mesa de centro con repisa', 'fotos/producto_8_ef33817f.jpeg', 'Mesa de centro con repisa inferior, patas de pino de 40 cm y travesaños de refuerzo. Garantía comercial de 12 meses.', '0.95 × 0.55 × 0.42 m', 0.950, 0.550, 0.420, 18.00, '40 kg sobre la cubierta', 25, 12, 2650.00, 6, 5, 1),
(9, 'MU-009', 'Consola recibidor con cajón', 'fotos/producto_9_95ae01e9.jpeg', 'Consola recibidor angosta con un cajón con corredera de 25 cm y patas de pino de 76 cm. Garantía comercial de 12 meses.', '1 × 0.35 × 0.78 m', 1.000, 0.350, 0.780, 19.00, '25 kg sobre la cubierta', 30, 12, 2890.00, 5, 4, 1),
(10, 'MU-010', 'Librero vertical angosto', 'fotos/producto_10_71bb1c31.jpeg', 'Librero vertical angosto con parales de pino de 165 cm, soportes laterales para repisas y anclaje antivuelco. Garantía comercial de 12 meses.', '0.55 × 0.32 × 1.65 m', 0.550, 0.320, 1.650, 24.00, '12 kg por repisa', 30, 12, 2950.00, 5, 6, 1);

-- --------------------------------------------------------

--
-- Table structure for table `producto_materiales`
--

CREATE TABLE `producto_materiales` (
  `producto_id` int NOT NULL,
  `materia_id` int NOT NULL,
  `largo_cm` decimal(10,2) DEFAULT NULL,
  `ancho_cm` decimal(10,2) DEFAULT NULL,
  `piezas` int NOT NULL DEFAULT '1',
  `cantidad` decimal(14,6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `producto_materiales`
--

INSERT INTO `producto_materiales` (`producto_id`, `materia_id`, `largo_cm`, `ancho_cm`, `piezas`, `cantidad`) VALUES
(1, 1, 240.00, 100.00, 1, 0.806235),
(1, 4, NULL, NULL, 1, 12.000000),
(1, 6, 100.00, 6.40, 2, 0.819672),
(1, 7, 73.00, 3.80, 4, 1.196721),
(1, 14, NULL, NULL, 1, 48.000000),
(1, 15, NULL, NULL, 1, 8.000000),
(1, 16, NULL, NULL, 1, 6.000000),
(1, 17, NULL, NULL, 1, 16.000000),
(1, 18, NULL, NULL, 1, 4.000000),
(1, 20, NULL, NULL, 1, 2.000000),
(1, 21, NULL, NULL, 1, 0.800000),
(1, 22, 28.00, 23.00, 3, 3.000000),
(1, 23, NULL, NULL, 1, 0.150000),
(1, 24, NULL, NULL, 1, 3.000000),
(1, 25, NULL, NULL, 1, 8.000000),
(1, 26, NULL, NULL, 1, 2.000000),
(1, 27, NULL, NULL, 1, 3.000000),
(2, 1, 60.00, 40.00, 1, 0.080623),
(2, 4, NULL, NULL, 1, 22.000000),
(2, 5, 75.00, 3.80, 4, 1.229508),
(2, 11, 40.00, NULL, 5, 5.000000),
(2, 13, NULL, NULL, 1, 10.000000),
(2, 14, NULL, NULL, 1, 96.000000),
(2, 17, NULL, NULL, 1, 24.000000),
(2, 18, NULL, NULL, 1, 4.000000),
(2, 19, NULL, NULL, 1, 1.000000),
(2, 21, NULL, NULL, 1, 1.000000),
(2, 22, 28.00, 23.00, 4, 4.000000),
(2, 23, NULL, NULL, 1, 0.250000),
(2, 24, NULL, NULL, 1, 3.500000),
(2, 25, NULL, NULL, 1, 8.000000),
(2, 26, NULL, NULL, 1, 3.000000),
(2, 27, NULL, NULL, 1, 3.500000),
(3, 2, 100.00, 30.00, 1, 0.100779),
(3, 4, NULL, NULL, 1, 8.000000),
(3, 6, 145.00, 6.40, 12, 7.131148),
(3, 8, 200.00, 6.40, 2, 1.311475),
(3, 14, NULL, NULL, 1, 72.000000),
(3, 15, NULL, NULL, 1, 12.000000),
(3, 16, NULL, NULL, 1, 6.000000),
(3, 17, NULL, NULL, 1, 24.000000),
(3, 18, NULL, NULL, 1, 6.000000),
(3, 21, NULL, NULL, 1, 0.900000),
(3, 22, 28.00, 23.00, 3, 3.000000),
(3, 23, NULL, NULL, 1, 0.200000),
(3, 24, NULL, NULL, 1, 4.000000),
(3, 25, NULL, NULL, 1, 8.000000),
(3, 26, NULL, NULL, 1, 2.000000),
(3, 27, NULL, NULL, 1, 4.000000),
(4, 2, 40.00, 39.98, 1, 0.053722),
(4, 3, 20.00, 20.00, 1, 0.013437),
(4, 4, NULL, NULL, 1, 14.000000),
(4, 5, 77.00, 3.80, 4, 1.262295),
(4, 7, 10.00, 3.80, 4, 0.163934),
(4, 14, NULL, NULL, 1, 64.000000),
(4, 15, NULL, NULL, 1, 8.000000),
(4, 16, NULL, NULL, 1, 4.000000),
(4, 17, NULL, NULL, 1, 16.000000),
(4, 18, NULL, NULL, 1, 4.000000),
(4, 19, NULL, NULL, 1, 1.000000),
(4, 21, NULL, NULL, 1, 0.900000),
(4, 22, 28.00, 23.00, 3, 3.000000),
(4, 23, NULL, NULL, 1, 0.150000),
(4, 24, NULL, NULL, 1, 2.500000),
(4, 25, NULL, NULL, 1, 8.000000),
(4, 26, NULL, NULL, 1, 2.000000),
(4, 27, NULL, NULL, 1, 3.000000),
(5, 1, 100.00, 100.00, 1, 0.335931),
(5, 4, NULL, NULL, 1, 10.000000),
(5, 6, 80.00, 6.40, 4, 1.311475),
(5, 7, 73.00, 3.80, 4, 1.196721),
(5, 14, NULL, NULL, 1, 40.000000),
(5, 15, NULL, NULL, 1, 8.000000),
(5, 16, NULL, NULL, 1, 4.000000),
(5, 17, NULL, NULL, 1, 16.000000),
(5, 18, NULL, NULL, 1, 4.000000),
(5, 21, NULL, NULL, 1, 0.700000),
(5, 22, 28.00, 23.00, 2, 2.000000),
(5, 23, NULL, NULL, 1, 0.150000),
(5, 24, NULL, NULL, 1, 3.000000),
(5, 25, NULL, NULL, 1, 8.000000),
(5, 26, NULL, NULL, 1, 2.000000),
(5, 27, NULL, NULL, 1, 3.000000),
(6, 1, 55.00, 55.00, 1, 0.101619),
(6, 3, 60.00, 60.00, 1, 0.120935),
(6, 4, NULL, NULL, 1, 6.000000),
(6, 6, 38.00, 6.40, 2, 0.311475),
(6, 7, 15.00, 3.80, 4, 0.245902),
(6, 10, 29.99, NULL, 2, 1.999333),
(6, 13, NULL, NULL, 1, 2.000000),
(6, 14, NULL, NULL, 1, 48.000000),
(6, 17, NULL, NULL, 1, 12.000000),
(6, 18, NULL, NULL, 1, 2.000000),
(6, 21, NULL, NULL, 1, 0.350000),
(6, 22, 28.00, 23.00, 1, 1.000000),
(6, 23, NULL, NULL, 1, 0.100000),
(6, 24, NULL, NULL, 1, 1.500000),
(6, 25, NULL, NULL, 1, 4.000000),
(6, 26, NULL, NULL, 1, 1.000000),
(6, 27, NULL, NULL, 1, 1.500000),
(7, 2, 100.00, 40.00, 1, 0.134372),
(7, 3, 70.00, 40.00, 1, 0.094061),
(7, 4, NULL, NULL, 1, 12.000000),
(7, 7, 16.00, 3.80, 5, 0.327869),
(7, 12, NULL, NULL, 1, 4.000000),
(7, 13, NULL, NULL, 1, 2.000000),
(7, 14, NULL, NULL, 1, 56.000000),
(7, 17, NULL, NULL, 1, 16.000000),
(7, 18, NULL, NULL, 1, 5.000000),
(7, 19, NULL, NULL, 1, 1.000000),
(7, 20, NULL, NULL, 1, 2.000000),
(7, 21, NULL, NULL, 1, 0.800000),
(7, 22, 28.00, 23.00, 3, 3.000000),
(7, 23, NULL, NULL, 1, 0.150000),
(7, 24, NULL, NULL, 1, 3.000000),
(7, 25, NULL, NULL, 1, 8.000000),
(7, 26, NULL, NULL, 1, 2.000000),
(7, 27, NULL, NULL, 1, 3.000000),
(8, 1, 100.00, 100.00, 1, 0.335931),
(8, 4, NULL, NULL, 1, 7.000000),
(8, 5, 50.00, 3.80, 4, 0.819672),
(8, 7, 40.00, 3.80, 4, 0.655738),
(8, 14, NULL, NULL, 1, 32.000000),
(8, 17, NULL, NULL, 1, 12.000000),
(8, 18, NULL, NULL, 1, 4.000000),
(8, 21, NULL, NULL, 1, 0.500000),
(8, 22, 28.00, 23.00, 2, 2.000000),
(8, 23, NULL, NULL, 1, 0.100000),
(8, 24, NULL, NULL, 1, 2.000000),
(8, 25, NULL, NULL, 1, 4.000000),
(8, 26, NULL, NULL, 1, 1.500000),
(8, 27, NULL, NULL, 1, 2.000000),
(9, 1, 20.00, 50.00, 1, 0.033593),
(9, 3, 20.00, 50.00, 1, 0.033593),
(9, 4, NULL, NULL, 1, 7.000000),
(9, 7, 76.00, 3.80, 4, 1.245902),
(9, 9, 25.00, NULL, 2, 2.000000),
(9, 13, NULL, NULL, 1, 1.000000),
(9, 14, NULL, NULL, 1, 36.000000),
(9, 17, NULL, NULL, 1, 12.000000),
(9, 18, NULL, NULL, 1, 4.000000),
(9, 19, NULL, NULL, 1, 1.000000),
(9, 20, NULL, NULL, 1, 1.000000),
(9, 21, NULL, NULL, 1, 0.450000),
(9, 22, 28.00, 23.00, 2, 2.000000),
(9, 23, NULL, NULL, 1, 0.100000),
(9, 24, NULL, NULL, 1, 2.000000),
(9, 25, NULL, NULL, 1, 4.000000),
(9, 26, NULL, NULL, 1, 1.500000),
(9, 27, NULL, NULL, 1, 2.000000),
(10, 2, 40.00, 40.00, 4, 0.214996),
(10, 3, 40.00, 40.00, 4, 0.214996),
(10, 4, NULL, NULL, 1, 11.000000),
(10, 5, 30.00, 3.80, 10, 1.229508),
(10, 7, 165.00, 3.80, 4, 2.704918),
(10, 14, NULL, NULL, 1, 60.000000),
(10, 15, NULL, NULL, 1, 8.000000),
(10, 16, NULL, NULL, 1, 4.000000),
(10, 17, NULL, NULL, 1, 16.000000),
(10, 18, NULL, NULL, 1, 4.000000),
(10, 19, NULL, NULL, 1, 1.000000),
(10, 21, NULL, NULL, 1, 0.600000),
(10, 22, 28.00, 23.00, 3, 3.000000),
(10, 23, NULL, NULL, 1, 0.150000),
(10, 24, NULL, NULL, 1, 2.500000),
(10, 25, NULL, NULL, 1, 8.000000),
(10, 26, NULL, NULL, 1, 2.000000),
(10, 27, NULL, NULL, 1, 2.500000);

-- --------------------------------------------------------

--
-- Table structure for table `proveedores`
--

CREATE TABLE `proveedores` (
  `id` int NOT NULL,
  `nombre` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `material_suministrado` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `correo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dias_entrega` int DEFAULT NULL,
  `estado` enum('activo','revisar') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'activo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `proveedores`
--

INSERT INTO `proveedores` (`id`, `nombre`, `material_suministrado`, `correo`, `dias_entrega`, `estado`) VALUES
(1, 'Maderas y Tableros del Bajío S.A. de C.V.', 'Tableros MDF, aglomerado melaminizado y láminas delgadas', 'ventas@tablerosdelbajio.example.mx', 3, 'activo'),
(2, 'Aserradero Pinos de Jalisco', 'Madera de pino aserrada y seca en estufa', 'pedidos@pinosdejalisco.example.mx', 5, 'activo'),
(3, 'Herrajes Industriales León', 'Correderas, bisagras y tiradores', 'cotizaciones@herrajesleon.example.mx', 2, 'activo'),
(4, 'Tornillería y Fijaciones Guanajuato', 'Tornillos, pernos, escuadras y taquetes', 'ventas@tornilleriagto.example.mx', 2, 'activo'),
(5, 'Barnices y Recubrimientos Aztlán', 'Barniz, lijas y adhesivos para madera', 'contacto@barnicesaztlan.example.mx', 4, 'activo'),
(6, 'Empaques Corrugados del Centro', 'Cartón, esquineros, espuma y polietileno', 'ventas@empaquescentro.example.mx', 3, 'activo'),
(7, 'Cantos y Chapas Mexicanas', 'Canto de PVC en rollo', 'pedidos@cantosmexicanos.example.mx', 6, 'revisar'),
(8, 'Accesorios para Mueble Sierra Gorda', 'Regatones, anclajes antivuelco y pasacables', 'ventas@sierragorda.example.mx', 4, 'activo');

-- --------------------------------------------------------

--
-- Table structure for table `restos`
--

CREATE TABLE `restos` (
  `id` int NOT NULL,
  `materia_id` int NOT NULL,
  `largo_cm` decimal(10,2) NOT NULL,
  `ancho_cm` decimal(10,2) DEFAULT NULL,
  `estado` enum('disponible','usado','descartado') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'disponible',
  `origen` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `origen_orden_id` int DEFAULT NULL,
  `usado_en_orden_id` int DEFAULT NULL,
  `creado_en` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `restos`
--

INSERT INTO `restos` (`id`, `materia_id`, `largo_cm`, `ancho_cm`, `estado`, `origen`, `origen_orden_id`, `usado_en_orden_id`, `creado_en`) VALUES
(1, 6, 44.00, 6.40, 'usado', 'Orden #1', 1, 6, '2026-06-05 08:00:00'),
(2, 6, 44.00, 6.40, 'usado', 'Orden #1', 1, 6, '2026-06-05 08:00:00'),
(3, 6, 44.00, 6.40, 'usado', 'Orden #1', 1, 6, '2026-06-05 08:00:00'),
(4, 6, 44.00, 6.40, 'usado', 'Orden #1', 1, 6, '2026-06-05 08:00:00'),
(5, 6, 44.00, 6.40, 'usado', 'Orden #1', 1, 6, '2026-06-05 08:00:00'),
(6, 6, 44.00, 6.40, 'usado', 'Orden #1', 1, 6, '2026-06-05 08:00:00'),
(7, 7, 25.00, 3.80, 'usado', 'Orden #1', 1, 4, '2026-06-05 08:00:00'),
(8, 7, 25.00, 3.80, 'usado', 'Orden #1', 1, 4, '2026-06-05 08:00:00'),
(9, 7, 25.00, 3.80, 'usado', 'Orden #1', 1, 4, '2026-06-05 08:00:00'),
(10, 7, 25.00, 3.80, 'usado', 'Orden #1', 1, 4, '2026-06-05 08:00:00'),
(11, 7, 25.00, 3.80, 'usado', 'Orden #1', 1, 4, '2026-06-05 08:00:00'),
(12, 7, 25.00, 3.80, 'usado', 'Orden #1', 1, 4, '2026-06-05 08:00:00'),
(13, 7, 25.00, 3.80, 'usado', 'Orden #1', 1, 4, '2026-06-05 08:00:00'),
(14, 7, 25.00, 3.80, 'usado', 'Orden #1', 1, 4, '2026-06-05 08:00:00'),
(15, 5, 94.00, 3.80, 'usado', 'Orden #2', 2, 4, '2026-06-12 08:00:00'),
(16, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(17, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(18, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(19, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(20, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(21, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(22, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(23, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(24, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(25, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(26, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(27, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(28, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(29, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(30, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(31, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(32, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(33, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(34, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(35, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 5, '2026-07-03 08:00:00'),
(36, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 6, '2026-07-03 08:00:00'),
(37, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 6, '2026-07-03 08:00:00'),
(38, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 6, '2026-07-03 08:00:00'),
(39, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 6, '2026-07-03 08:00:00'),
(40, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 6, '2026-07-03 08:00:00'),
(41, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(42, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(43, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(44, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(45, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(46, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(47, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(48, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(49, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(50, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(51, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(52, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(53, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(54, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(55, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(56, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(57, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(58, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(59, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(60, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 13, '2026-07-03 08:00:00'),
(61, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 14, '2026-07-03 08:00:00'),
(62, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 14, '2026-07-03 08:00:00'),
(63, 6, 99.00, 6.40, 'usado', 'Orden #3', 3, 14, '2026-07-03 08:00:00'),
(64, 5, 90.00, 3.80, 'usado', 'Orden #4', 4, 8, '2026-07-10 08:00:00'),
(65, 7, 164.00, 3.80, 'usado', 'Orden #4', 4, 5, '2026-07-10 08:00:00'),
(66, 7, 18.00, 3.80, 'usado', 'Orden #5', 5, 6, '2026-07-31 08:00:00'),
(67, 7, 25.00, 3.80, 'usado', 'Orden #5', 5, 6, '2026-07-31 08:00:00'),
(68, 7, 25.00, 3.80, 'usado', 'Orden #5', 5, 6, '2026-07-31 08:00:00'),
(69, 7, 25.00, 3.80, 'usado', 'Orden #5', 5, 6, '2026-07-31 08:00:00'),
(70, 7, 25.00, 3.80, 'usado', 'Orden #5', 5, 6, '2026-07-31 08:00:00'),
(71, 7, 25.00, 3.80, 'usado', 'Orden #5', 5, 6, '2026-07-31 08:00:00'),
(72, 7, 25.00, 3.80, 'usado', 'Orden #5', 5, 6, '2026-07-31 08:00:00'),
(73, 7, 10.00, 3.80, 'disponible', 'Orden #6', 6, NULL, '2026-08-07 08:00:00'),
(74, 7, 10.00, 3.80, 'disponible', 'Orden #6', 6, NULL, '2026-08-07 08:00:00'),
(75, 7, 10.00, 3.80, 'disponible', 'Orden #6', 6, NULL, '2026-08-07 08:00:00'),
(76, 7, 10.00, 3.80, 'disponible', 'Orden #6', 6, NULL, '2026-08-07 08:00:00'),
(77, 7, 10.00, 3.80, 'disponible', 'Orden #6', 6, NULL, '2026-08-07 08:00:00'),
(78, 7, 10.00, 3.80, 'disponible', 'Orden #6', 6, NULL, '2026-08-07 08:00:00'),
(79, 7, 109.00, 3.80, 'usado', 'Orden #6', 6, 7, '2026-08-07 08:00:00'),
(80, 7, 13.00, 3.80, 'disponible', 'Orden #7', 7, NULL, '2026-08-21 08:00:00'),
(81, 7, 180.00, 3.80, 'usado', 'Orden #7', 7, 8, '2026-08-21 08:00:00'),
(82, 5, 40.00, 3.80, 'usado', 'Orden #8', 8, 10, '2026-09-04 08:00:00'),
(83, 5, 44.00, 3.80, 'usado', 'Orden #8', 8, 10, '2026-09-04 08:00:00'),
(84, 5, 44.00, 3.80, 'usado', 'Orden #8', 8, 10, '2026-09-04 08:00:00'),
(85, 5, 44.00, 3.80, 'usado', 'Orden #8', 8, 10, '2026-09-04 08:00:00'),
(86, 5, 44.00, 3.80, 'usado', 'Orden #8', 8, 10, '2026-09-04 08:00:00'),
(87, 5, 44.00, 3.80, 'usado', 'Orden #8', 8, 10, '2026-09-04 08:00:00'),
(88, 5, 44.00, 3.80, 'usado', 'Orden #8', 8, 10, '2026-09-04 08:00:00'),
(89, 5, 44.00, 3.80, 'usado', 'Orden #8', 8, 10, '2026-09-04 08:00:00'),
(90, 5, 94.00, 3.80, 'usado', 'Orden #8', 8, 10, '2026-09-04 08:00:00'),
(91, 7, 20.00, 3.80, 'usado', 'Orden #8', 8, 14, '2026-09-04 08:00:00'),
(92, 7, 84.00, 3.80, 'usado', 'Orden #8', 8, 9, '2026-09-04 08:00:00'),
(93, 7, 16.00, 3.80, 'usado', 'Orden #9', 9, 14, '2026-09-11 08:00:00'),
(94, 7, 16.00, 3.80, 'usado', 'Orden #9', 9, 14, '2026-09-11 08:00:00'),
(95, 7, 16.00, 3.80, 'usado', 'Orden #9', 9, 14, '2026-09-11 08:00:00'),
(96, 7, 16.00, 3.80, 'usado', 'Orden #9', 9, 14, '2026-09-11 08:00:00'),
(97, 7, 16.00, 3.80, 'usado', 'Orden #9', 9, 14, '2026-09-11 08:00:00'),
(98, 7, 16.00, 3.80, 'usado', 'Orden #9', 9, 14, '2026-09-11 08:00:00'),
(99, 7, 16.00, 3.80, 'usado', 'Orden #9', 9, 14, '2026-09-11 08:00:00'),
(100, 7, 92.00, 3.80, 'usado', 'Orden #9', 9, 13, '2026-09-11 08:00:00'),
(101, 5, 154.00, 3.80, 'usado', 'Orden #10', 10, 12, '2026-09-25 08:00:00'),
(102, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(103, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(104, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(105, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(106, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(107, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(108, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(109, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(110, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(111, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(112, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(113, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(114, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(115, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(116, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(117, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 11, '2026-09-25 08:00:00'),
(118, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(119, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(120, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(121, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(122, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(123, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(124, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(125, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(126, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(127, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(128, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(129, 7, 79.00, 3.80, 'usado', 'Orden #10', 10, 13, '2026-09-25 08:00:00'),
(130, 6, 44.00, 6.40, 'usado', 'Orden #11', 11, 14, '2026-10-02 08:00:00'),
(131, 6, 44.00, 6.40, 'usado', 'Orden #11', 11, 14, '2026-10-02 08:00:00'),
(132, 6, 44.00, 6.40, 'usado', 'Orden #11', 11, 14, '2026-10-02 08:00:00'),
(133, 6, 44.00, 6.40, 'usado', 'Orden #11', 11, 14, '2026-10-02 08:00:00'),
(134, 5, 94.00, 3.80, 'disponible', 'Orden #12', 12, NULL, '2026-10-16 08:00:00'),
(135, 7, 19.00, 3.80, 'usado', 'Orden #13', 13, 14, '2026-11-06 08:00:00'),
(136, 7, 25.00, 3.80, 'usado', 'Orden #13', 13, 14, '2026-11-06 08:00:00'),
(137, 7, 25.00, 3.80, 'usado', 'Orden #13', 13, 14, '2026-11-06 08:00:00'),
(138, 7, 171.00, 3.80, 'usado', 'Orden #13', 13, 14, '2026-11-06 08:00:00'),
(139, 6, 168.00, 6.40, 'usado', 'Orden #14', 14, 15, '2026-11-13 08:00:00'),
(140, 7, 10.00, 3.80, 'disponible', 'Orden #14', 14, NULL, '2026-11-13 08:00:00'),
(141, 7, 10.00, 3.80, 'disponible', 'Orden #14', 14, NULL, '2026-11-13 08:00:00'),
(142, 7, 214.00, 3.80, 'disponible', 'Orden #14', 14, NULL, '2026-11-13 08:00:00'),
(143, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(144, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(145, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(146, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(147, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(148, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(149, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(150, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(151, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(152, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(153, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(154, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(155, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(156, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(157, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(158, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(159, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(160, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(161, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(162, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(163, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(164, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(165, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(166, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(167, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(168, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(169, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(170, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(171, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(172, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(173, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(174, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(175, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(176, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00'),
(177, 6, 99.00, 6.40, 'disponible', 'Orden #15', 15, NULL, '2026-11-20 08:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int NOT NULL,
  `nombre` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `rol` enum('admin','cliente') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'cliente',
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `creado_en` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `usuarios`
--

INSERT INTO `usuarios` (`id`, `nombre`, `correo`, `password_hash`, `rol`, `activo`, `creado_en`) VALUES
(1, 'Administrador del sistema', 'admin@capnchecos.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'admin', 1, '2026-05-15 09:00:00'),
(2, 'Mariana Ocampo Fuentes', 'mariana.ocampo@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-06-10 11:20:00'),
(3, 'Luis Fernando Barrientos', 'lf.barrientos@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-06-12 18:05:00'),
(4, 'Karla Gutiérrez Mora', 'karla.gutierrez@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-07-03 10:40:00'),
(5, 'Andrés Beltrán Cisneros', 'andres.beltran@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-07-15 16:30:00'),
(6, 'Ximena Paredes Lozano', 'ximena.paredes@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-08-01 12:10:00'),
(7, 'Ricardo Domínguez Soto', 'ricardo.dominguez@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-08-10 09:55:00'),
(8, 'Valeria Escamilla Rojas', 'valeria.escamilla@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-08-28 14:25:00'),
(9, 'Fernando Tapia Contreras', 'fernando.tapia@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-09-05 17:45:00'),
(10, 'Sofía Lara Villanueva', 'sofia.lara@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-09-20 13:00:00'),
(11, 'Emilio Cervantes Ibarra', 'emilio.cervantes@correo.example.mx', 'scrypt:32768:8:1$1VGxIRFDYkpkGjBw$7f8ef6bfbe2105c85685ed7b474d7da521bcd6ff52e50b37abbe9aeb92929d1837f7c90f65c72c398d0ab3fb4d79851eb849158f1c37a6ee5e77744d22e385f5', 'cliente', 1, '2026-10-01 10:15:00'),
(12, 'admin', 'admin', 'scrypt:32768:8:1$6LUhRaKWvL40OK41$cb2dfa24029f91d4524a6762164d986efb69db532ff113a1098f4b685442e5d10d00a912bb30376788844601c55062c928d0bbd795793adc08698e524c462a2a', 'admin', 1, '2026-11-26 21:53:09'),
(13, 'rafael camacho', 'rafa@correo.com', 'scrypt:32768:8:1$6XG4WvN7idJsVBOX$f89a8da767e95514604b00e05ee8df708c121f079e4e321c8285dd63886381c51b82adb32319b7d364e2862f64466dfeb184edc6dcc5075623ef12d1b88899fe', 'cliente', 1, '2026-11-28 05:52:00');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `clientes`
--
ALTER TABLE `clientes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `usuario_id` (`usuario_id`);

--
-- Indexes for table `compras`
--
ALTER TABLE `compras`
  ADD PRIMARY KEY (`id`),
  ADD KEY `proveedor_id` (`proveedor_id`),
  ADD KEY `materia_id` (`materia_id`);

--
-- Indexes for table `empleados`
--
ALTER TABLE `empleados`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `entregas`
--
ALTER TABLE `entregas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `pedido_id` (`pedido_id`);

--
-- Indexes for table `materias_primas`
--
ALTER TABLE `materias_primas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `sku` (`sku`),
  ADD KEY `proveedor_id` (`proveedor_id`);

--
-- Indexes for table `mermas`
--
ALTER TABLE `mermas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `materia_id` (`materia_id`),
  ADD KEY `origen_orden_id` (`origen_orden_id`);

--
-- Indexes for table `metricas_mercadeo`
--
ALTER TABLE `metricas_mercadeo`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `fecha` (`fecha`);

--
-- Indexes for table `movimientos_inventario`
--
ALTER TABLE `movimientos_inventario`
  ADD PRIMARY KEY (`id`),
  ADD KEY `producto_id` (`producto_id`);

--
-- Indexes for table `movimientos_materia_prima`
--
ALTER TABLE `movimientos_materia_prima`
  ADD PRIMARY KEY (`id`),
  ADD KEY `materia_id` (`materia_id`);

--
-- Indexes for table `ordenes_materiales`
--
ALTER TABLE `ordenes_materiales`
  ADD PRIMARY KEY (`orden_id`,`materia_id`),
  ADD KEY `materia_id` (`materia_id`);

--
-- Indexes for table `ordenes_produccion`
--
ALTER TABLE `ordenes_produccion`
  ADD PRIMARY KEY (`id`),
  ADD KEY `producto_id` (`producto_id`);

--
-- Indexes for table `orden_empleados`
--
ALTER TABLE `orden_empleados`
  ADD PRIMARY KEY (`orden_id`,`empleado_id`),
  ADD KEY `empleado_id` (`empleado_id`);

--
-- Indexes for table `pagos`
--
ALTER TABLE `pagos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pedido_id` (`pedido_id`);

--
-- Indexes for table `pedidos`
--
ALTER TABLE `pedidos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `folio` (`folio`),
  ADD KEY `cliente_id` (`cliente_id`);

--
-- Indexes for table `pedido_detalles`
--
ALTER TABLE `pedido_detalles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pedido_id` (`pedido_id`),
  ADD KEY `producto_id` (`producto_id`);

--
-- Indexes for table `productos`
--
ALTER TABLE `productos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `sku` (`sku`);

--
-- Indexes for table `producto_materiales`
--
ALTER TABLE `producto_materiales`
  ADD PRIMARY KEY (`producto_id`,`materia_id`),
  ADD KEY `materia_id` (`materia_id`);

--
-- Indexes for table `proveedores`
--
ALTER TABLE `proveedores`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `restos`
--
ALTER TABLE `restos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `materia_id` (`materia_id`),
  ADD KEY `origen_orden_id` (`origen_orden_id`),
  ADD KEY `usado_en_orden_id` (`usado_en_orden_id`);

--
-- Indexes for table `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `correo` (`correo`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `clientes`
--
ALTER TABLE `clientes`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `compras`
--
ALTER TABLE `compras`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- AUTO_INCREMENT for table `empleados`
--
ALTER TABLE `empleados`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `entregas`
--
ALTER TABLE `entregas`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `materias_primas`
--
ALTER TABLE `materias_primas`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `mermas`
--
ALTER TABLE `mermas`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=149;

--
-- AUTO_INCREMENT for table `metricas_mercadeo`
--
ALTER TABLE `metricas_mercadeo`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `movimientos_inventario`
--
ALTER TABLE `movimientos_inventario`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `movimientos_materia_prima`
--
ALTER TABLE `movimientos_materia_prima`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=300;

--
-- AUTO_INCREMENT for table `ordenes_produccion`
--
ALTER TABLE `ordenes_produccion`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `pagos`
--
ALTER TABLE `pagos`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `pedidos`
--
ALTER TABLE `pedidos`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `pedido_detalles`
--
ALTER TABLE `pedido_detalles`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `productos`
--
ALTER TABLE `productos`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `proveedores`
--
ALTER TABLE `proveedores`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `restos`
--
ALTER TABLE `restos`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=178;

--
-- AUTO_INCREMENT for table `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `clientes`
--
ALTER TABLE `clientes`
  ADD CONSTRAINT `clientes_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `compras`
--
ALTER TABLE `compras`
  ADD CONSTRAINT `compras_ibfk_1` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedores` (`id`),
  ADD CONSTRAINT `compras_ibfk_2` FOREIGN KEY (`materia_id`) REFERENCES `materias_primas` (`id`);

--
-- Constraints for table `entregas`
--
ALTER TABLE `entregas`
  ADD CONSTRAINT `entregas_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `materias_primas`
--
ALTER TABLE `materias_primas`
  ADD CONSTRAINT `materias_primas_ibfk_1` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedores` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `mermas`
--
ALTER TABLE `mermas`
  ADD CONSTRAINT `mermas_ibfk_1` FOREIGN KEY (`materia_id`) REFERENCES `materias_primas` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `mermas_ibfk_2` FOREIGN KEY (`origen_orden_id`) REFERENCES `ordenes_produccion` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `movimientos_inventario`
--
ALTER TABLE `movimientos_inventario`
  ADD CONSTRAINT `movimientos_inventario_ibfk_1` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `movimientos_materia_prima`
--
ALTER TABLE `movimientos_materia_prima`
  ADD CONSTRAINT `movimientos_materia_prima_ibfk_1` FOREIGN KEY (`materia_id`) REFERENCES `materias_primas` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `ordenes_materiales`
--
ALTER TABLE `ordenes_materiales`
  ADD CONSTRAINT `ordenes_materiales_ibfk_1` FOREIGN KEY (`orden_id`) REFERENCES `ordenes_produccion` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `ordenes_materiales_ibfk_2` FOREIGN KEY (`materia_id`) REFERENCES `materias_primas` (`id`);

--
-- Constraints for table `ordenes_produccion`
--
ALTER TABLE `ordenes_produccion`
  ADD CONSTRAINT `ordenes_produccion_ibfk_1` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`);

--
-- Constraints for table `orden_empleados`
--
ALTER TABLE `orden_empleados`
  ADD CONSTRAINT `orden_empleados_ibfk_1` FOREIGN KEY (`orden_id`) REFERENCES `ordenes_produccion` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `orden_empleados_ibfk_2` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `pagos`
--
ALTER TABLE `pagos`
  ADD CONSTRAINT `pagos_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `pedidos`
--
ALTER TABLE `pedidos`
  ADD CONSTRAINT `pedidos_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`);

--
-- Constraints for table `pedido_detalles`
--
ALTER TABLE `pedido_detalles`
  ADD CONSTRAINT `pedido_detalles_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `pedido_detalles_ibfk_2` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`);

--
-- Constraints for table `producto_materiales`
--
ALTER TABLE `producto_materiales`
  ADD CONSTRAINT `producto_materiales_ibfk_1` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `producto_materiales_ibfk_2` FOREIGN KEY (`materia_id`) REFERENCES `materias_primas` (`id`);

--
-- Constraints for table `restos`
--
ALTER TABLE `restos`
  ADD CONSTRAINT `restos_ibfk_1` FOREIGN KEY (`materia_id`) REFERENCES `materias_primas` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `restos_ibfk_2` FOREIGN KEY (`origen_orden_id`) REFERENCES `ordenes_produccion` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `restos_ibfk_3` FOREIGN KEY (`usado_en_orden_id`) REFERENCES `ordenes_produccion` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
