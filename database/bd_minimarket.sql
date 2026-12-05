-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 30-06-2026 a las 22:37:54
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `bd_minimarket`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ajuste_inventario`
--

CREATE TABLE `ajuste_inventario` (
  `idAjuste` int(11) NOT NULL,
  `idLote` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `stockSistema` int(11) NOT NULL COMMENT 'Stock que registraba el sistema antes del ajuste',
  `stockFisico` int(11) NOT NULL COMMENT 'Stock contado físicamente',
  `diferencia` int(11) NOT NULL COMMENT 'stockFisico - stockSistema  (negativo = faltante)',
  `motivo` varchar(200) NOT NULL,
  `supervisorAut` varchar(100) NOT NULL COMMENT 'Nombre del supervisor que autorizó el PIN',
  `usuarioRegistra` varchar(50) NOT NULL COMMENT 'Usuario logueado que ejecutó el conteo',
  `fechaAjuste` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `ajuste_inventario`
--

INSERT INTO `ajuste_inventario` (`idAjuste`, `idLote`, `idProducto`, `stockSistema`, `stockFisico`, `diferencia`, `motivo`, `supervisorAut`, `usuarioRegistra`, `fechaAjuste`) VALUES
(1, 21, 7, 101, 100, -1, 'Error de conteo anterior', 'Carlos Ramirez', 'almacen', '2026-06-30 15:00:46'),
(2, 28, 30, 50, 49, -1, 'Error de conteo anterior', 'Maria Torres', 'almacen', '2026-06-30 15:30:45');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auditoria`
--

CREATE TABLE `auditoria` (
  `idAuditoria` int(11) NOT NULL,
  `usuario` varchar(50) DEFAULT NULL,
  `accion` varchar(200) DEFAULT NULL,
  `fecha` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `auditoria`
--

INSERT INTO `auditoria` (`idAuditoria`, `usuario`, `accion`, `fecha`) VALUES
(1, 'admin', 'Registro inicial del sistema', '2026-06-09 13:30:11'),
(2, 'admin', 'Inició sesión', '2026-06-28 17:54:03'),
(3, 'admin', 'Cerró sesión', '2026-06-28 17:59:49'),
(4, 'admin', 'Inició sesión', '2026-06-28 17:59:51'),
(5, 'admin', 'Inició sesión', '2026-06-28 18:03:38'),
(6, 'admin', 'Inició sesión', '2026-06-28 18:09:32'),
(7, 'admin', 'Inició sesión', '2026-06-28 18:12:57'),
(8, 'admin', 'Inició sesión', '2026-06-28 18:15:11'),
(9, 'admin', 'Cerró sesión', '2026-06-28 18:18:07'),
(10, 'admin', 'Inició sesión', '2026-06-28 18:18:15'),
(11, 'admin', 'Inició sesión', '2026-06-28 18:22:02'),
(12, 'admin', 'Inició sesión', '2026-06-28 18:22:04'),
(13, 'admin', 'Cerró sesión', '2026-06-28 18:23:08'),
(14, 'almacen', 'Intento de login fallido', '2026-06-28 18:23:10'),
(15, 'almacen', 'Inició sesión', '2026-06-28 18:23:25'),
(16, 'almacen', 'Cerró sesión', '2026-06-28 18:24:02'),
(17, 'cajero', 'Inició sesión', '2026-06-28 18:24:04'),
(18, 'cajero', 'Cerró sesión', '2026-06-28 18:24:08'),
(19, 'inventario', 'Intento de login fallido', '2026-06-28 18:24:11'),
(20, 'inventario', 'Inició sesión', '2026-06-28 18:24:24'),
(21, 'inventario', 'Cerró sesión', '2026-06-28 18:24:38'),
(22, 'admin', 'Inició sesión', '2026-06-28 18:24:45'),
(23, 'admin', 'Cerró sesión', '2026-06-28 18:26:41'),
(24, 'cajero', 'Inició sesión', '2026-06-28 18:26:43'),
(25, 'cajero', 'Cerró sesión', '2026-06-28 18:31:46'),
(26, 'almacen', 'Inició sesión', '2026-06-28 18:31:48'),
(27, 'almacen', 'Cerró sesión', '2026-06-28 18:31:51'),
(28, 'inventario', 'Inició sesión', '2026-06-28 18:31:55'),
(29, 'inventario', 'Cerró sesión', '2026-06-28 18:32:01'),
(30, 'admin', 'Inició sesión', '2026-06-28 18:32:03'),
(31, 'admin', 'Inició sesión', '2026-06-28 18:45:56'),
(32, 'admin', 'Actualizó proveedor ID: 1', '2026-06-28 18:47:01'),
(33, 'admin', 'Cerró sesión', '2026-06-28 18:53:15'),
(34, 'admin', 'Inició sesión', '2026-06-28 18:53:18'),
(35, 'admin', 'Cerró sesión', '2026-06-28 18:53:20'),
(36, 'almacen', 'Inició sesión', '2026-06-28 18:53:22'),
(37, 'almacen', 'Cerró sesión', '2026-06-28 18:53:24'),
(38, 'cajero', 'Inició sesión', '2026-06-28 18:53:26'),
(39, 'cajero', 'Cerró sesión', '2026-06-28 18:53:42'),
(40, 'almacen', 'Inició sesión', '2026-06-28 18:53:48'),
(41, 'admin', 'Inició sesión', '2026-06-28 21:21:25'),
(42, 'admin', 'Cerró sesión', '2026-06-28 21:36:07'),
(43, 'cajero', 'Inició sesión', '2026-06-28 21:36:10'),
(44, 'almacen', 'Inició sesión', '2026-06-28 21:52:16'),
(45, 'almacen', 'Cerró sesión', '2026-06-28 21:52:28'),
(46, 'cajero', 'Inició sesión', '2026-06-28 21:52:33'),
(47, 'cajero', 'Cerró sesión', '2026-06-28 21:56:19'),
(48, 'almacen', 'Inició sesión', '2026-06-28 21:56:21'),
(49, 'admin', 'Inició sesión', '2026-06-28 22:56:14'),
(50, 'admin', 'Inició sesión', '2026-06-28 23:16:13'),
(51, 'admin', 'Inició sesión', '2026-06-28 23:26:41'),
(52, 'cajero', 'Intento de login fallido', '2026-06-28 23:36:03'),
(53, 'cajero', 'Intento de login fallido', '2026-06-28 23:36:17'),
(54, 'cajero', 'Intento de login fallido', '2026-06-28 23:36:25'),
(55, 'cajero', 'Intento de login fallido', '2026-06-28 23:36:32'),
(56, 'cajero', 'Intento de login fallido', '2026-06-28 23:36:37'),
(57, 'cajero', 'Intento de login bloqueado temporalmente por demasiados intentos fallidos', '2026-06-28 23:36:47'),
(58, 'admin', 'Inició sesión', '2026-06-28 23:45:03'),
(59, 'admin', 'Inició sesión', '2026-06-29 12:09:03'),
(60, 'admin', 'Inició sesión', '2026-06-29 12:44:52'),
(61, 'admin', 'PIN validado por supervisor: Maria Torres', '2026-06-29 12:46:43'),
(62, 'admin', 'Ajuste inventario: Leche Gloria 1L | Sistema=45 | Fisico=46 | Diferencia=1 | Motivo: Error de conteo anterior | Autorizado: Maria Torres', '2026-06-29 12:46:43'),
(63, 'admin', 'Registró lote de producto ID: 7', '2026-06-29 13:00:35'),
(64, 'admin', 'Inició sesión', '2026-06-29 13:02:11'),
(65, 'admin', 'Inició sesión', '2026-06-29 13:11:26'),
(66, 'admin', 'Inició sesión', '2026-06-29 13:12:27'),
(67, 'admin', 'Inició sesión', '2026-06-29 13:16:20'),
(68, 'admin', 'Cerró sesión', '2026-06-29 13:17:33'),
(69, 'almacen', 'Inició sesión', '2026-06-29 13:17:42'),
(70, 'almacen', 'Cerró sesión', '2026-06-29 13:17:53'),
(71, 'almacen', 'Inició sesión', '2026-06-29 13:17:59'),
(72, 'almacen', 'Cerró sesión', '2026-06-29 13:18:24'),
(73, 'almacen', 'Inició sesión', '2026-06-29 13:18:27'),
(74, 'almacen', 'Cerró sesión', '2026-06-29 13:18:29'),
(75, 'admin', 'Inició sesión', '2026-06-29 13:18:32'),
(76, 'admin', 'Cerró sesión', '2026-06-29 13:18:34'),
(77, 'cajero', 'Inició sesión', '2026-06-29 13:18:38'),
(78, 'cajero', 'Cerró sesión', '2026-06-29 13:18:40'),
(79, 'inventario', 'Inició sesión', '2026-06-29 13:18:45'),
(80, 'almacen', 'Inició sesión', '2026-06-29 13:28:37'),
(81, 'admin', 'Inició sesión', '2026-06-29 13:52:12'),
(82, 'admin', 'Inició sesión', '2026-06-29 15:12:20'),
(83, 'admin', 'Cerró sesión', '2026-06-29 15:12:25'),
(84, 'cajero', 'Inició sesión', '2026-06-29 15:12:28'),
(85, 'cajero', 'Cerró sesión', '2026-06-29 15:29:57'),
(86, 'cajero', 'Inició sesión', '2026-06-29 15:30:01'),
(87, 'cajero', 'Cerró sesión', '2026-06-29 15:39:57'),
(88, 'admin', 'Inició sesión', '2026-06-29 15:39:59'),
(89, 'admin', 'Confirmó venta por S/. 442.5', '2026-06-29 16:03:58'),
(90, 'admin', 'Inició sesión', '2026-06-29 18:22:50'),
(91, 'admin', 'Cerró sesión', '2026-06-29 18:22:54'),
(92, 'inventario', 'Inició sesión', '2026-06-29 18:22:57'),
(93, 'inventario', 'Cerró sesión', '2026-06-29 18:22:58'),
(94, 'almacen', 'Inició sesión', '2026-06-29 18:23:01'),
(95, 'almacen', 'Cerró sesión', '2026-06-29 18:23:04'),
(96, 'cajero', 'Inició sesión', '2026-06-29 18:23:06'),
(97, 'cajero', 'Cerró sesión', '2026-06-29 18:23:08'),
(98, 'admin', 'Inició sesión', '2026-06-30 14:11:04'),
(99, 'admin', 'Cerró sesión', '2026-06-30 14:17:30'),
(100, 'inventario', 'Inició sesión', '2026-06-30 14:17:33'),
(101, 'inventario', 'Cerró sesión', '2026-06-30 14:17:36'),
(102, 'almacen', 'Inició sesión', '2026-06-30 14:17:40'),
(103, 'almacen', 'Cerró sesión', '2026-06-30 14:17:42'),
(104, 'cajero', 'Inició sesión', '2026-06-30 14:17:44'),
(105, 'cajero', 'Cerró sesión', '2026-06-30 14:17:51'),
(106, 'admin', 'Inició sesión', '2026-06-30 14:22:03'),
(107, 'admin', 'Cerró sesión', '2026-06-30 14:30:58'),
(108, 'almacen', 'Inició sesión', '2026-06-30 14:31:00'),
(109, 'almacen', 'Cerró sesión', '2026-06-30 14:31:04'),
(110, 'cajero', 'Inició sesión', '2026-06-30 14:31:07'),
(111, 'cajero', 'Cerró sesión', '2026-06-30 14:31:12'),
(112, 'admin', 'Inició sesión', '2026-06-30 14:31:14'),
(113, 'admin', 'Cerró sesión', '2026-06-30 14:32:00'),
(114, 'almacen', 'Inició sesión', '2026-06-30 14:32:03'),
(115, 'almacen', 'PIN validado por supervisor: Carlos Ramirez', '2026-06-30 14:35:09'),
(116, 'almacen', 'Ajuste inventario: Leche Gloria 1L | Sistema=46 | Fisico=47 | Diferencia=1 | Motivo: Error de conteo anterior | Autorizado: Carlos Ramirez', '2026-06-30 14:35:10'),
(117, 'almacen', 'Cerró sesión', '2026-06-30 14:35:31'),
(118, 'admin', 'Intento de login fallido', '2026-06-30 14:35:33'),
(119, 'admin', 'Inició sesión', '2026-06-30 14:35:52'),
(120, 'admin', 'Cerró sesión', '2026-06-30 14:36:35'),
(121, 'admin', 'Intento de login fallido', '2026-06-30 14:49:45'),
(122, 'inventario', 'Inició sesión', '2026-06-30 14:49:48'),
(123, 'admin', 'Intento de login fallido', '2026-06-30 14:55:06'),
(124, 'almacen', 'Inició sesión', '2026-06-30 14:55:14'),
(125, 'almacen', 'Cerró sesión', '2026-06-30 15:00:04'),
(126, 'almacen', 'Inició sesión', '2026-06-30 15:00:07'),
(127, 'almacen', 'PIN validado por supervisor: Carlos Ramirez', '2026-06-30 15:00:46'),
(128, 'almacen', 'Ajuste inventario: Galletas Soda Field (Lote #21) | Sistema=101 | Fisico=100 | Diferencia=-1 | Motivo: Error de conteo anterior | Autorizado: Carlos Ramirez', '2026-06-30 15:00:47'),
(129, 'almacen', 'Inició sesión', '2026-06-30 15:04:24'),
(130, 'almacen', 'Cerró sesión', '2026-06-30 15:04:51'),
(131, 'almacen', 'Inició sesión', '2026-06-30 15:04:54'),
(132, 'almacen', 'Cerró sesión', '2026-06-30 15:10:16'),
(133, 'admin', 'Intento de login fallido', '2026-06-30 15:10:18'),
(134, 'admin', 'Inició sesión', '2026-06-30 15:10:29'),
(135, 'admin', 'Cerró sesión', '2026-06-30 15:11:15'),
(136, 'almacen', 'Inició sesión', '2026-06-30 15:11:21'),
(137, 'almacen', 'Cerró sesión', '2026-06-30 15:16:34'),
(138, 'admin', 'Inició sesión', '2026-06-30 15:16:37'),
(139, 'admin', 'Registró lote de producto ID: 30', '2026-06-30 15:29:30'),
(140, 'admin', 'Cerró sesión', '2026-06-30 15:29:57'),
(141, 'almacen', 'Inició sesión', '2026-06-30 15:29:59'),
(142, 'almacen', 'PIN validado por supervisor: Maria Torres', '2026-06-30 15:30:45'),
(143, 'almacen', 'Ajuste inventario: Pañales Pampers M x20 (Lote #28) | Sistema=50 | Fisico=49 | Diferencia=-1 | Motivo: Error de conteo anterior | Autorizado: Maria Torres', '2026-06-30 15:30:45'),
(144, 'almacen', 'Cerró sesión', '2026-06-30 15:31:01'),
(145, 'admin', 'Inició sesión', '2026-06-30 15:31:03'),
(146, 'admin', 'Cerró sesión', '2026-06-30 15:31:20'),
(147, 'admin', 'Inició sesión', '2026-06-30 15:31:22'),
(148, 'admin', 'Cerró sesión', '2026-06-30 15:31:24'),
(149, 'almacen', 'Inició sesión', '2026-06-30 15:31:26'),
(150, 'almacen', 'Cerró sesión', '2026-06-30 15:32:14'),
(151, 'admin', 'Inició sesión', '2026-06-30 15:32:19');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `categoria`
--

CREATE TABLE `categoria` (
  `idCategoria` int(11) NOT NULL,
  `nombreCategoria` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `categoria`
--

INSERT INTO `categoria` (`idCategoria`, `nombreCategoria`) VALUES
(1, 'Bebidas'),
(2, 'Lacteos'),
(3, 'Abarrotes'),
(4, 'Snacks'),
(5, 'Limpieza');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `contrato`
--

CREATE TABLE `contrato` (
  `idContrato` int(11) NOT NULL,
  `idUsuario` int(11) NOT NULL,
  `tipoContrato` varchar(50) NOT NULL,
  `sueldo` decimal(10,2) NOT NULL,
  `fechaInicio` date NOT NULL,
  `fechaFin` date DEFAULT NULL,
  `estado` varchar(20) DEFAULT 'VIGENTE'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `contrato`
--

INSERT INTO `contrato` (`idContrato`, `idUsuario`, `tipoContrato`, `sueldo`, `fechaInicio`, `fechaFin`, `estado`) VALUES
(1, 1, 'Indefinido', 1500.00, '2026-01-01', '2026-06-27', 'FINALIZADO'),
(2, 2, 'Indefinido', 1300.00, '2026-01-01', NULL, 'VIGENTE'),
(3, 3, 'Plazo Fijo', 1200.00, '2026-01-01', NULL, 'VIGENTE'),
(4, 4, 'Plazo Fijo', 1200.00, '2026-01-01', '2026-06-28', 'FINALIZADO'),
(5, 4, 'Part Time', 600.00, '2026-06-28', NULL, 'VIGENTE'),
(6, 1, 'Part Time', 600.00, '2026-06-27', NULL, 'VIGENTE');


--
-- Estructura de tabla para la tabla `correlativo_comprobante`
-- (controla la serie y el ultimo numero emitido de cada tipo de comprobante)
--

CREATE TABLE `correlativo_comprobante` (
  `tipoComprobante` varchar(10) NOT NULL,
  `serie` varchar(4) NOT NULL,
  `ultimoNumero` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`tipoComprobante`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `correlativo_comprobante` (`tipoComprobante`, `serie`, `ultimoNumero`) VALUES
('BOLETA', 'B001', 7),
('FACTURA', 'F001', 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_venta`
--

CREATE TABLE `detalle_venta` (
  `idDetalle` int(11) NOT NULL,
  `idVenta` int(11) DEFAULT NULL,
  `idProducto` int(11) DEFAULT NULL,
  `cantidad` int(11) DEFAULT NULL,
  `precio` decimal(10,2) DEFAULT NULL,
  `subtotal` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `detalle_venta`
--

INSERT INTO `detalle_venta` (`idDetalle`, `idVenta`, `idProducto`, `cantidad`, `precio`, `subtotal`) VALUES
(1, 1, 6, 2, 2.50, 5.00),
(2, 1, 1, 3, 4.80, 14.40),
(3, 2, 1, 2, 4.80, 9.60),
(4, 2, 6, 1, 2.50, 2.50),
(5, 3, 6, 2, 2.50, 5.00),
(6, 3, 22, 2, 4.70, 9.40),
(7, 3, 3, 2, 9.50, 19.00),
(8, 3, 6, 4, 2.50, 10.00),
(9, 3, 3, 2, 9.50, 19.00),
(10, 4, 6, 3, 2.50, 7.50),
(11, 4, 1, 4, 4.80, 19.20),
(12, 5, 6, 7, 2.50, 17.50),
(13, 6, 1, 3, 4.80, 14.40),
(14, 6, 2, 7, 3.00, 21.00),
(15, 7, 6, 150, 2.50, 375.00);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `entrada_inventario`
--

CREATE TABLE `entrada_inventario` (
  `idEntrada` int(11) NOT NULL,
  `fechaEntrada` date DEFAULT NULL,
  `cantidad` int(11) NOT NULL,
  `observacion` varchar(200) DEFAULT NULL,
  `idProducto` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `entrada_inventario`
--

INSERT INTO `entrada_inventario` (`idEntrada`, `fechaEntrada`, `cantidad`, `observacion`, `idProducto`) VALUES
(1, '2026-06-09', 50, 'Ingreso inicial', 1),
(2, '2026-06-09', 80, 'Ingreso inicial', 2),
(3, '2026-06-09', 40, 'Ingreso inicial', 3),
(4, '2026-06-09', 60, 'Ingreso inicial', 4);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `lote`
--

CREATE TABLE `lote` (
  `idLote` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `fechaIngreso` date DEFAULT NULL,
  `fechaVencimiento` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `lote`
--

INSERT INTO `lote` (`idLote`, `idProducto`, `cantidad`, `fechaIngreso`, `fechaVencimiento`) VALUES
(17, 6, 0, '2026-06-26', '2026-06-29'),
(18, 6, 0, '2026-06-26', '2026-06-30'),
(19, 6, 0, '2026-06-27', '2026-06-13'),
(20, 6, 25, '2026-06-27', '2026-06-30'),
(21, 7, 100, '2026-06-29', '2026-07-09'),
(25, 28, 150, '2026-06-30', '2027-06-30'),
(26, 8, 250, '2026-06-30', '2026-12-27'),
(27, 30, 60, '2026-06-30', '2027-12-22'),
(28, 30, 49, '2026-06-30', '2026-07-13');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `merma`
--

CREATE TABLE `merma` (
  `idMerma` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `motivo` varchar(100) DEFAULT NULL,
  `fecha` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `merma`
--

INSERT INTO `merma` (`idMerma`, `idProducto`, `cantidad`, `motivo`, `fecha`) VALUES
(1, 1, 1, 'golpeado', '2026-06-26'),
(2, 6, 2, 'golpeado', '2026-06-26'),
(3, 6, 2, 'golpeado', '2026-06-26'),
(4, 6, 3, 'robo', '2026-06-27'),
(5, 6, 4, 'robo', '2026-06-27'),
(6, 6, 2, 'Robo', '2026-06-28'),
(7, 6, 5, 'Faltante sin explicacion', '2026-06-28'),
(8, 6, 3, 'Da�ado', '2026-06-28'),
(9, 1, 5, 'Vencido', '2026-06-28');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `producto`
--

CREATE TABLE `producto` (
  `idProducto` int(11) NOT NULL,
  `nombreProducto` varchar(100) NOT NULL,
  `descripcion` varchar(200) DEFAULT NULL,
  `precioCompra` decimal(10,2) NOT NULL,
  `precioVenta` decimal(10,2) NOT NULL,
  `stock` int(11) DEFAULT 0,
  `stockMinimo` int(11) DEFAULT 5,
  `idCategoria` int(11) DEFAULT NULL,
  `idProveedor` int(11) DEFAULT NULL,
  `estado` varchar(20) DEFAULT 'ACTIVO',
  `tipoIgv` varchar(10) DEFAULT 'GRAVADO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `producto`
--

INSERT INTO `producto` (`idProducto`, `nombreProducto`, `descripcion`, `precioCompra`, `precioVenta`, `stock`, `stockMinimo`, `idCategoria`, `idProveedor`, `estado`, `tipoIgv`) VALUES
(1, 'Leche Gloria 1L', 'Leche evaporada', 3.20, 4.80, 47, 22, 2, 1, 'ACTIVO', 'EXONERADO'),
(2, 'Coca Cola 500ml', 'Gaseosa personal', 1.80, 3.00, 140, 25, 1, 3, 'ACTIVO', 'GRAVADO'),
(3, 'Aceite Primor 1L', 'Aceite vegetal', 7.50, 9.50, 7, 15, 3, 2, 'ACTIVO', 'EXONERADO'),
(4, 'Papas Lays', 'Snack personal', 1.20, 2.00, 112, 20, 4, 2, 'ACTIVO', 'GRAVADO'),
(5, 'Detergente Ariel 1Kg', 'Detergente en polvo', 8.50, 11.90, 40, 10, 5, 2, 'ACTIVO', 'GRAVADO'),
(6, 'Pepsi', 'peque�a', 2.00, 2.50, 8, 34, 2, 2, 'ACTIVO', 'GRAVADO'),
(7, 'Galletas Soda Field', 'Galletas saladas paquete x6', 2.10, 3.50, 190, 20, 4, 2, 'ACTIVO', 'GRAVADO'),
(8, 'Inca Kola 500ml', 'Gaseosa personal', 1.90, 3.20, 380, 25, 1, 3, 'ACTIVO', 'GRAVADO'),
(22, 'Leche Laive 1L', 'Leche evaporada', 3.10, 4.70, 33, 15, 2, 1, 'ACTIVO', 'EXONERADO'),
(28, 'Nescafe Clasico 170g', 'Cafe soluble', 12.50, 16.90, 150, 10, 3, 6, 'ACTIVO', 'GRAVADO'),
(29, 'Inca Kola 500ml', 'Gaseosa personal', 1.80, 3.20, 0, 25, 1, 7, 'ACTIVO', 'GRAVADO'),
(30, 'Pañales Pampers M x20', 'Panales bebe talla M', 18.00, 24.90, 109, 8, 5, 8, 'ACTIVO', 'GRAVADO'),
(31, 'Producto Prueba 1', 'Producto de prueba para eliminar', 1.00, 2.00, 0, 5, 3, 1, 'ACTIVO', 'GRAVADO'),
(32, 'Producto Prueba 2', 'Producto de prueba para eliminar', 1.00, 2.00, 0, 5, 3, 1, 'ACTIVO', 'GRAVADO'),
(33, 'Producto Prueba 3', 'Producto de prueba para eliminar', 1.00, 2.00, 0, 5, 3, 1, 'ACTIVO', 'GRAVADO');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `proveedor`
--

CREATE TABLE `proveedor` (
  `idProveedor` int(11) NOT NULL,
  `razonSocial` varchar(100) NOT NULL,
  `ruc` varchar(11) NOT NULL,
  `direccion` varchar(150) DEFAULT NULL,
  `telefono` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `proveedor`
--

INSERT INTO `proveedor` (`idProveedor`, `razonSocial`, `ruc`, `direccion`, `telefono`) VALUES
(1, 'Gloria S.A.', '20100190797', 'Cusco', '987654327'),
(2, 'Alicorp S.A.A.', '20100055237', 'Lima', '999111222'),
(3, 'Backus S.A.', '20100113610', 'Lima', '988777666'),
(6, 'Nestle Peru S.A.', '20100079622', 'Lima', '986123456'),
(7, 'Arca Continental Lindley S.A.', '20100128056', 'Lima', '985234567'),
(8, 'Procter & Gamble Peru S.R.L.', '20100130204', 'Lima', '984345678');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rol`
--

CREATE TABLE `rol` (
  `idRol` int(11) NOT NULL,
  `nombreRol` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `rol`
--

INSERT INTO `rol` (`idRol`, `nombreRol`) VALUES
(1, 'Administrador'),
(2, 'Jefe Inventario'),
(3, 'Cajero'),
(4, 'Almacenero');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario`
--

CREATE TABLE `usuario` (
  `idUsuario` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `dni` varchar(8) DEFAULT NULL,
  `usuario` varchar(50) NOT NULL,
  `clave` varchar(100) NOT NULL,
  `idRol` int(11) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `correo` varchar(100) DEFAULT NULL,
  `estado` varchar(20) DEFAULT 'ACTIVO',
  `pin` varchar(60) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuario`
--

INSERT INTO `usuario` (`idUsuario`, `nombre`, `dni`, `usuario`, `clave`, `idRol`, `telefono`, `correo`, `estado`, `pin`) VALUES
(1, 'Carlos Ramirez', '58623659', 'admin', '$2a$10$gKjt35IBwjadHJycJDSvS.wduxNl05RqJoIk6T6VoOtqchAyGrzhm', 1, '962356857', 'Carlos@gmail.com', 'ACTIVO', '$2a$10$f6q98LEaeb5tj.ILrQq4k.ten9T8URN7Q.uRtW3eK7QUS2RIHe2Q.'),
(2, 'Maria Torres', '45678912', 'inventario', '$2a$10$220ncwaqEcUhAt.RwXwRruPw0A/qF1zZBY737/yRpi3UYcY7a2Ywq', 2, '987654321', 'maria.torres@gmail.com', 'ACTIVO', '$2a$10$suWNbeSD6Q/OJnMQhTVgBOlgSUUnI9.2CwIUU8m5YCB6Pij5C.zVq'),
(3, 'Luis Perez', '78912345', 'cajero', '$2a$10$BXS9pGQp3FOugIuN8RiXWOCzT3XCaBA4CG34oQIP5fEOHsrPkjGeK', 3, '912345678', 'luis.perez@gmail.com', 'ACTIVO', NULL),
(4, 'Jose Flores', '32165498', 'almacen', '$2a$10$Q/p/.WOtwGZr1lMNHHOf1eA5MLlLBFgxtNmZCKKi75zuBLAbPtUJy', 4, '923456789', 'jose.flores@gmail.com', 'ACTIVO', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `venta`
--

CREATE TABLE `venta` (
  `idVenta` int(11) NOT NULL,
  `fechaVenta` date DEFAULT NULL,
  `total` decimal(10,2) DEFAULT NULL,
  `idUsuario` int(11) DEFAULT NULL,
  `igv` decimal(10,2) DEFAULT 0.00,
  `metodoPago` varchar(20) DEFAULT 'EFECTIVO',
  `vuelto` decimal(10,2) DEFAULT 0.00,
  `tipoComprobante` varchar(10) NOT NULL DEFAULT 'BOLETA',
  `serie` varchar(4) DEFAULT NULL,
  `numero` int(11) DEFAULT NULL,
  `clienteDocumento` varchar(11) DEFAULT NULL,
  `clienteNombre` varchar(150) DEFAULT NULL,
  `clienteDireccion` varchar(200) DEFAULT NULL,
  `horaVenta` time DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `venta`
--

INSERT INTO `venta` (`idVenta`, `fechaVenta`, `total`, `idUsuario`, `igv`, `metodoPago`, `vuelto`, `tipoComprobante`, `serie`, `numero`, `clienteDocumento`, `clienteNombre`, `clienteDireccion`, `horaVenta`) VALUES
(1, '2026-06-27', 20.30, 1, 0.90, 'EFECTIVO', 0.70, 'BOLETA', 'B001', 1, NULL, 'CLIENTE VARIOS', NULL, '09:15:22'),
(2, '2026-06-27', 12.55, 1, 0.45, 'YAPE', 0.00, 'BOLETA', 'B001', 2, NULL, 'CLIENTE VARIOS', NULL, '10:42:08'),
(3, '2026-06-27', 65.10, 1, 2.70, 'EFECTIVO', 4.90, 'BOLETA', 'B001', 3, NULL, 'CLIENTE VARIOS', NULL, '11:30:45'),
(4, '2026-06-27', 28.05, 3, 1.35, 'EFECTIVO', 1.95, 'BOLETA', 'B001', 4, NULL, 'CLIENTE VARIOS', NULL, '12:18:33'),
(5, '2026-06-27', 20.65, 2, 3.15, 'EFECTIVO', 0.35, 'BOLETA', 'B001', 5, NULL, 'CLIENTE VARIOS', NULL, '15:07:51'),
(6, '2026-06-28', 39.18, 1, 3.78, 'EFECTIVO', 0.82, 'BOLETA', 'B001', 6, NULL, 'CLIENTE VARIOS', NULL, '17:25:14'),
(7, '2026-06-29', 442.50, 1, 67.50, 'TARJETA_DEBITO', 0.00, 'BOLETA', 'B001', 7, NULL, 'CLIENTE VARIOS', NULL, '16:03:58');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `ajuste_inventario`
--
ALTER TABLE `ajuste_inventario`
  ADD PRIMARY KEY (`idAjuste`),
  ADD KEY `idx_ajuste_producto` (`idProducto`),
  ADD KEY `idx_ajuste_fecha` (`fechaAjuste`),
  ADD KEY `fk_ajuste_lote` (`idLote`);

--
-- Indices de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD PRIMARY KEY (`idAuditoria`);

--
-- Indices de la tabla `categoria`
--
ALTER TABLE `categoria`
  ADD PRIMARY KEY (`idCategoria`);

--
-- Indices de la tabla `contrato`
--
ALTER TABLE `contrato`
  ADD PRIMARY KEY (`idContrato`),
  ADD KEY `idUsuario` (`idUsuario`);

--
-- Indices de la tabla `detalle_venta`
--
ALTER TABLE `detalle_venta`
  ADD PRIMARY KEY (`idDetalle`),
  ADD KEY `idVenta` (`idVenta`),
  ADD KEY `idProducto` (`idProducto`);

--
-- Indices de la tabla `entrada_inventario`
--
ALTER TABLE `entrada_inventario`
  ADD PRIMARY KEY (`idEntrada`),
  ADD KEY `idProducto` (`idProducto`);

--
-- Indices de la tabla `lote`
--
ALTER TABLE `lote`
  ADD PRIMARY KEY (`idLote`),
  ADD KEY `idProducto` (`idProducto`);

--
-- Indices de la tabla `merma`
--
ALTER TABLE `merma`
  ADD PRIMARY KEY (`idMerma`),
  ADD KEY `idProducto` (`idProducto`);

--
-- Indices de la tabla `producto`
--
ALTER TABLE `producto`
  ADD PRIMARY KEY (`idProducto`),
  ADD KEY `idCategoria` (`idCategoria`),
  ADD KEY `idProveedor` (`idProveedor`),
  ADD KEY `idx_producto_nombre` (`nombreProducto`);

--
-- Indices de la tabla `proveedor`
--
ALTER TABLE `proveedor`
  ADD PRIMARY KEY (`idProveedor`);

--
-- Indices de la tabla `rol`
--
ALTER TABLE `rol`
  ADD PRIMARY KEY (`idRol`);

--
-- Indices de la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`idUsuario`),
  ADD UNIQUE KEY `usuario` (`usuario`),
  ADD KEY `idRol` (`idRol`),
  ADD KEY `idx_usuario_login` (`usuario`);

--
-- Indices de la tabla `venta`
--
ALTER TABLE `venta`
  ADD PRIMARY KEY (`idVenta`),
  ADD KEY `idUsuario` (`idUsuario`),
  ADD KEY `idx_venta_fecha` (`fechaVenta`),
  ADD UNIQUE KEY `uk_comprobante` (`serie`,`numero`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `ajuste_inventario`
--
ALTER TABLE `ajuste_inventario`
  MODIFY `idAjuste` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  MODIFY `idAuditoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=152;

--
-- AUTO_INCREMENT de la tabla `categoria`
--
ALTER TABLE `categoria`
  MODIFY `idCategoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `contrato`
--
ALTER TABLE `contrato`
  MODIFY `idContrato` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `detalle_venta`
--
ALTER TABLE `detalle_venta`
  MODIFY `idDetalle` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT de la tabla `entrada_inventario`
--
ALTER TABLE `entrada_inventario`
  MODIFY `idEntrada` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `lote`
--
ALTER TABLE `lote`
  MODIFY `idLote` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT de la tabla `merma`
--
ALTER TABLE `merma`
  MODIFY `idMerma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `producto`
--
ALTER TABLE `producto`
  MODIFY `idProducto` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT de la tabla `proveedor`
--
ALTER TABLE `proveedor`
  MODIFY `idProveedor` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `rol`
--
ALTER TABLE `rol`
  MODIFY `idRol` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `usuario`
--
ALTER TABLE `usuario`
  MODIFY `idUsuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `venta`
--
ALTER TABLE `venta`
  MODIFY `idVenta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `ajuste_inventario`
--
ALTER TABLE `ajuste_inventario`
  ADD CONSTRAINT `ajuste_ibfk_1` FOREIGN KEY (`idProducto`) REFERENCES `producto` (`idProducto`),
  ADD CONSTRAINT `fk_ajuste_lote` FOREIGN KEY (`idLote`) REFERENCES `lote` (`idLote`);

--
-- Filtros para la tabla `contrato`
--
ALTER TABLE `contrato`
  ADD CONSTRAINT `contrato_ibfk_1` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`idUsuario`);

--
-- Filtros para la tabla `detalle_venta`
--
ALTER TABLE `detalle_venta`
  ADD CONSTRAINT `detalle_venta_ibfk_1` FOREIGN KEY (`idVenta`) REFERENCES `venta` (`idVenta`),
  ADD CONSTRAINT `detalle_venta_ibfk_2` FOREIGN KEY (`idProducto`) REFERENCES `producto` (`idProducto`);

--
-- Filtros para la tabla `entrada_inventario`
--
ALTER TABLE `entrada_inventario`
  ADD CONSTRAINT `entrada_inventario_ibfk_1` FOREIGN KEY (`idProducto`) REFERENCES `producto` (`idProducto`);

--
-- Filtros para la tabla `lote`
--
ALTER TABLE `lote`
  ADD CONSTRAINT `lote_ibfk_1` FOREIGN KEY (`idProducto`) REFERENCES `producto` (`idProducto`);

--
-- Filtros para la tabla `merma`
--
ALTER TABLE `merma`
  ADD CONSTRAINT `merma_ibfk_1` FOREIGN KEY (`idProducto`) REFERENCES `producto` (`idProducto`);

--
-- Filtros para la tabla `producto`
--
ALTER TABLE `producto`
  ADD CONSTRAINT `producto_ibfk_1` FOREIGN KEY (`idCategoria`) REFERENCES `categoria` (`idCategoria`),
  ADD CONSTRAINT `producto_ibfk_2` FOREIGN KEY (`idProveedor`) REFERENCES `proveedor` (`idProveedor`);

--
-- Filtros para la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD CONSTRAINT `usuario_ibfk_1` FOREIGN KEY (`idRol`) REFERENCES `rol` (`idRol`);

--
-- Filtros para la tabla `venta`
--
ALTER TABLE `venta`
  ADD CONSTRAINT `venta_ibfk_1` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`idUsuario`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
