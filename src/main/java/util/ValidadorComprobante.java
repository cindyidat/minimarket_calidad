package util;

/*
 * ==========================================================================
 * CÓDIGO REFACTORIZADO (Semana 12) - CLASE NUEVA
 * Archivo : util/ValidadorComprobante.java
 *
 * Motivo  : la validación de boleta/factura (DNI, RUC, razón social,
 *           dirección, longitudes y "CLIENTE VARIOS") estaba dentro de
 *           ServletConfirmarVenta.doPost(), mezclada con sesión y
 *           redirecciones, y repetía los textos "FACTURA" y "BOLETA".
 *
 * Cambios : se extrajo a esta clase, que devuelve un Resultado con los datos
 *           ya normalizados y el mensaje de error (si lo hay). El método
 *           privado limpiar() del servlet se movió aquí. "FACTURA" y
 *           "BOLETA" pasaron a constantes.
 *
 * Comportamiento: IGUAL que la versión original (mismas reglas y mismos
 * mensajes de error).
 * ==========================================================================
 */
/** Valida los datos de la boleta o factura antes de confirmar la venta. */
public class ValidadorComprobante {

    /** Resultado de validar: datos ya normalizados y, si hay problema, el mensaje. */
    public static class Resultado {

        private final String tipo;
        private final String documento;
        private final String nombre;
        private final String direccion;
        private final String error;

        Resultado(String tipo, String documento, String nombre,
                  String direccion, String error) {
            this.tipo = tipo;
            this.documento = documento;
            this.nombre = nombre;
            this.direccion = direccion;
            this.error = error;
        }

        public boolean esValido()      { return error == null; }
        public String getError()       { return error; }
        public String getTipo()        { return tipo; }
        public String getDocumento()   { return documento; }
        public String getNombre()      { return nombre; }
        public String getDireccion()   { return direccion; }
    }

    public static final String FACTURA = "FACTURA";
    public static final String BOLETA  = "BOLETA";

    private ValidadorComprobante() {
    }

    /**
     * Valida los datos del comprobante tal como llegan del formulario
     * (pueden venir null o con espacios).
     */
    public static Resultado validar(String tipoComprobante,
                                    String clienteDocumento,
                                    String clienteNombre,
                                    String clienteDireccion) {

        String tipo      = limpiar(tipoComprobante);
        String documento = limpiar(clienteDocumento);
        String nombre    = limpiar(clienteNombre);
        String direccion = limpiar(clienteDireccion);

        if (!FACTURA.equals(tipo)) {
            tipo = BOLETA;
        }

        String error = null;

        if (FACTURA.equals(tipo)) {

            // Factura: RUC, razón social y dirección obligatorios
            if (!documento.matches("\\d{11}")) {
                error = "Para emitir una factura debe ingresar un RUC de 11 dígitos.";
            } else if (nombre.isEmpty()) {
                error = "Para emitir una factura debe ingresar la razón social del cliente.";
            } else if (direccion.isEmpty()) {
                error = "Para emitir una factura debe ingresar la dirección del cliente.";
            }

        } else {

            // Boleta: cliente opcional. Si no da datos, "CLIENTE VARIOS"
            if (documento.isEmpty() && nombre.isEmpty()) {
                nombre = "CLIENTE VARIOS";
                direccion = "";
            } else if (!documento.matches("\\d{8}")) {
                error = "El DNI debe tener 8 dígitos.";
            } else if (nombre.isEmpty()) {
                error = "Ingrese el nombre del cliente junto con su DNI, "
                      + "o deje ambos campos vacíos para una boleta a cliente varios.";
            }
        }

        if (error == null && (nombre.length() > 150 || direccion.length() > 200)) {
            error = "El nombre (máx. 150) o la dirección (máx. 200) son demasiado largos.";
        }

        return new Resultado(tipo, documento, nombre, direccion, error);
    }

    /** Quita espacios y convierte null en cadena vacía (antes: método privado del servlet). */
    static String limpiar(String valor) {
        return (valor == null) ? "" : valor.trim();
    }
}
