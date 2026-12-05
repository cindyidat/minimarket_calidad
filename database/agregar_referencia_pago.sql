-- Referencia del pago electronico (tarjeta o Yape/Plin).
-- Tarjeta: "Tarjeta ****1234 - Aut. 123456"; Yape/Plin: "Op. 123456789".
-- Efectivo: NULL.
ALTER TABLE venta
    ADD COLUMN referenciaPago VARCHAR(60) NULL AFTER metodoPago;
