package util;

import java.util.List;

import bean.BeanCarrito;

/*
 * ==========================================================================
 * CÓDIGO REFACTORIZADO (Semana 12) - CLASE NUEVA
 * Archivo : util/CalculadoraVenta.java
 *
 * Motivo  : el cálculo de op. gravada, op. exonerada, IGV, total y vuelto
 *           estaba escrito dentro de ServletConfirmarVenta.doPost(),
 *           mezclado con sesión, base de datos y redirecciones.
 *
 * Cambios : se extrajo a esta clase, que no depende de servlets ni de la BD.
 *           El número suelto 0.18 pasó a ser la constante TASA_IGV, y los
 *           textos "GRAVADO" y "EFECTIVO" pasaron a constantes.
 *
 * Comportamiento: IGUAL que la versión original (mismas reglas y mismos
 * redondeos; se mantiene double a propósito).
 * ==========================================================================
 */
/** Calcula los importes de una venta (IGV, total y vuelto). */
public class CalculadoraVenta {

    /** IGV vigente en Perú (antes era el número 0.18 suelto dentro del servlet). */
    public static final double TASA_IGV = 0.18;

    /** Tipo de IGV de un producto afecto al impuesto. */
    public static final String TIPO_GRAVADO = "GRAVADO";

    /** Método de pago que permite calcular vuelto. */
    public static final String PAGO_EFECTIVO = "EFECTIVO";
    /** Desde este monto la boleta exige identificar al cliente con DNI (confirmar en SUNAT). */
    public static final double LIMITE_BOLETA_SIN_IDENTIFICAR = 700.0;

    private final double opGravada;
    private final double opExonerada;
    private final double igv;
    private final double total;

    /** Calcula los importes de la venta a partir del carrito. */
    public CalculadoraVenta(List<BeanCarrito> carrito) {

        double gravada   = 0;
        double exonerada = 0;

        for (BeanCarrito item : carrito) {
            if (TIPO_GRAVADO.equals(item.getTipoIgv())) {
                gravada   += item.getSubtotal();
            } else {
                exonerada += item.getSubtotal();
            }
        }

        this.opGravada   = gravada;
        this.opExonerada = exonerada;
        this.igv   = Math.round(gravada * TASA_IGV * 100.0) / 100.0;
        this.total = Math.round((gravada + exonerada + this.igv) * 100.0) / 100.0;
    }

    /**
     * Calcula el vuelto. Solo aplica si el pago es EFECTIVO y se ingresó
     * un monto de entrega; en cualquier otro caso es 0.
     *
     * Comportamiento de la versión original (se conserva a propósito, porque
     * refactorizar no cambia lo que hace el programa):
     * - si el monto entregado es menor al total, el vuelto queda en 0;
     * - si el monto no es un número, Double.parseDouble lanza
     *   NumberFormatException.
     */
    public static double calcularVuelto(String metodoPago,
                                        String montoEntrega,
                                        double total) {

        double vuelto = 0;

        if (PAGO_EFECTIVO.equals(metodoPago)) {
            if (montoEntrega != null && !montoEntrega.isEmpty()) {
                double monto = Double.parseDouble(montoEntrega);
                vuelto = Math.round((monto - total) * 100.0) / 100.0;
                if (vuelto < 0) vuelto = 0;
            }
        }

        return vuelto;
    }

    public double getOpGravada()   { return opGravada; }
    public double getOpExonerada() { return opExonerada; }
    public double getIgv()         { return igv; }
    public double getTotal()       { return total; }
}
