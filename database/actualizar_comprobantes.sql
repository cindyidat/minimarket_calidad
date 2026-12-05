-- Ejecutar UNA SOLA VEZ si ya tienes importada la base bd_minimarket anterior.
-- (Si importas bd_minimarket.sql completo, NO hace falta este script.)
USE bd_minimarket;

ALTER TABLE `venta`
  ADD COLUMN `tipoComprobante` varchar(10) NOT NULL DEFAULT 'BOLETA',
  ADD COLUMN `serie` varchar(4) DEFAULT NULL,
  ADD COLUMN `numero` int(11) DEFAULT NULL,
  ADD COLUMN `clienteDocumento` varchar(11) DEFAULT NULL,
  ADD COLUMN `clienteNombre` varchar(150) DEFAULT NULL,
  ADD COLUMN `clienteDireccion` varchar(200) DEFAULT NULL,
  ADD COLUMN `horaVenta` time DEFAULT NULL;

-- Las ventas anteriores no guardaban la hora: se les asigna una referencial
UPDATE `venta` SET `horaVenta` = '12:00:00' WHERE `horaVenta` IS NULL;

-- Las ventas anteriores se numeran como boletas B001 en orden de registro
SET @n = 0;
UPDATE `venta`
   SET `serie` = 'B001', `numero` = (@n := @n + 1), `clienteNombre` = 'CLIENTE VARIOS'
 ORDER BY `idVenta`;

ALTER TABLE `venta` ADD UNIQUE KEY `uk_comprobante` (`serie`,`numero`);

CREATE TABLE IF NOT EXISTS `correlativo_comprobante` (
  `tipoComprobante` varchar(10) NOT NULL,
  `serie` varchar(4) NOT NULL,
  `ultimoNumero` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`tipoComprobante`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `correlativo_comprobante` (`tipoComprobante`, `serie`, `ultimoNumero`)
VALUES ('BOLETA', 'B001', (SELECT COALESCE(MAX(`numero`),0) FROM `venta` WHERE `serie`='B001')),
       ('FACTURA', 'F001', 0);
