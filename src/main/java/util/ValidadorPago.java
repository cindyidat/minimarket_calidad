package util;

/**
 * Valida los datos de referencia que pide cada medio de pago electronico.
 *
 * - Tarjeta (debito o credito): ultimos 4 digitos y codigo de autorizacion
 *   que vienen impresos en el voucher del POS.
 * - Yape / Plin: codigo de operacion que muestra la app del cliente.
 * - Efectivo: no pide referencia.
 *
 * Nunca se pide ni se guarda el PIN de la tarjeta.
 */
public final class ValidadorPago {

    private ValidadorPago() {
    }

    /**
     * @return la referencia a guardar en la venta (null para efectivo).
     * @throws IllegalArgumentException con el mensaje para el usuario si falta o es invalido.
     */
    public static String referencia(String metodoPago,
                                    String ultimos4,
                                    String autorizacion,
                                    String operacion) {

        String m = metodoPago == null ? "" : metodoPago.trim();

        if (m.startsWith("TARJETA")) {
            String u = limpiar(ultimos4);
            String a = limpiar(autorizacion).toUpperCase();

            if (!u.matches("\\d{4}")) {
                throw new IllegalArgumentException(
                        "Ingrese los ultimos 4 digitos de la tarjeta (los del voucher).");
            }
            if (!a.matches("[A-Z0-9]{6}")) {
                throw new IllegalArgumentException(
                        "Ingrese el codigo de autorizacion de 6 caracteres del voucher.");
            }
            String tipo = "TARJETA_DEBITO".equals(m) ? "Debito" : "Credito";
            return "Tarjeta " + tipo + " ****" + u + " - Aut. " + a;
        }

        if ("YAPE".equals(m) || "PLIN".equals(m)) {
            String o = limpiar(operacion).toUpperCase();

            if (!o.matches("[A-Z0-9]{3,20}")) {
                throw new IllegalArgumentException(
                        "Ingrese el codigo de operacion de " + (m.equals("YAPE") ? "Yape" : "Plin") + ".");
            }
            return (m.equals("YAPE") ? "Yape" : "Plin") + " - Op. " + o;
        }

        return null;
    }

    private static String limpiar(String s) {
        return s == null ? "" : s.trim();
    }
}
