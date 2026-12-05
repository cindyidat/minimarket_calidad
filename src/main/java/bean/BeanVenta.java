package bean;

public class BeanVenta {

    private String referenciaPago;
    private int idVenta;
    private String fechaVenta;
    private String horaVenta;
    private double total;
    private int idUsuario;
    private double igv;
    private String metodoPago;
    private double vuelto;
    private String nombreUsuario;

    public BeanVenta() {
    }

    public BeanVenta(int idVenta,
            String fechaVenta,
            double total,
            int idUsuario) {

        this.idVenta = idVenta;
        this.fechaVenta = fechaVenta;
        this.total = total;
        this.idUsuario = idUsuario;
    }

    public int getIdVenta() {
        return idVenta;
    }

    public void setIdVenta(int idVenta) {
        this.idVenta = idVenta;
    }

    public String getFechaVenta() {
        return fechaVenta;
    }

    public void setFechaVenta(String fechaVenta) {
        this.fechaVenta = fechaVenta;
    }

    public String getHoraVenta() { return horaVenta; }
    public void setHoraVenta(String horaVenta) { this.horaVenta = horaVenta; }

    public double getTotal() {
        return total;
    }

    public void setTotal(double total) {
        this.total = total;
    }

    public int getIdUsuario() {
        return idUsuario;
    }

    public void setIdUsuario(int idUsuario) {
        this.idUsuario = idUsuario;
    }
    public double getIgv() { return igv; }
    public void setIgv(double igv) { this.igv = igv; }

    public String getMetodoPago() { return metodoPago; }
    public void setMetodoPago(String metodoPago) { this.metodoPago = metodoPago; }

    public double getVuelto() { return vuelto; }
    public void setVuelto(double vuelto) { this.vuelto = vuelto; }

    // ── COMPROBANTE DE PAGO ─────────────────────────
    private String tipoComprobante = "BOLETA";   // BOLETA | FACTURA
    private String serie;
    private int numero;
    private String clienteDocumento;             // DNI (boleta) o RUC (factura)
    private String clienteNombre;                // nombre o razón social
    private String clienteDireccion;

    public String getTipoComprobante() { return tipoComprobante; }
    public void setTipoComprobante(String tipoComprobante) { this.tipoComprobante = tipoComprobante; }

    public String getSerie() { return serie; }
    public void setSerie(String serie) { this.serie = serie; }

    public int getNumero() { return numero; }
    public void setNumero(int numero) { this.numero = numero; }

    public String getClienteDocumento() { return clienteDocumento; }
    public void setClienteDocumento(String clienteDocumento) { this.clienteDocumento = clienteDocumento; }

    public String getClienteNombre() { return clienteNombre; }
    public void setClienteNombre(String clienteNombre) { this.clienteNombre = clienteNombre; }

    public String getClienteDireccion() { return clienteDireccion; }
    public void setClienteDireccion(String clienteDireccion) { this.clienteDireccion = clienteDireccion; }

    /** Número completo del comprobante, por ejemplo B001-00000008. */
    /** Nombre del usuario (cajero) que registr\u00f3 la venta. */
    public String getNombreUsuario() {
        return nombreUsuario;
    }

    public void setNombreUsuario(String nombreUsuario) {
        this.nombreUsuario = nombreUsuario;
    }

    public String getNumeroComprobante() {
        if (serie == null) return "";
        return serie + "-" + String.format("%08d", numero);
    }

    /** Nombre legible del tipo: "Boleta" o "Factura". */
    public String getNombreTipoComprobante() {
        return "FACTURA".equals(tipoComprobante) ? "Factura" : "Boleta";
    }

    public String getReferenciaPago() { return referenciaPago; }
    public void setReferenciaPago(String referenciaPago) { this.referenciaPago = referenciaPago; }
}
