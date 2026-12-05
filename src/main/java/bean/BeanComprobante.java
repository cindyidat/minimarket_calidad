package bean;

import java.util.ArrayList;

/**
 * Todo lo necesario para mostrar un comprobante: la venta, el cajero,
 * las líneas de detalle y los montos por tipo de operación.
 */
public class BeanComprobante {

    public static class Linea {
        private int cantidad;
        private String descripcion;
        private double precio;
        private double subtotal;
        private String tipoIgv;

        public int getCantidad() { return cantidad; }
        public void setCantidad(int cantidad) { this.cantidad = cantidad; }

        public String getDescripcion() { return descripcion; }
        public void setDescripcion(String descripcion) { this.descripcion = descripcion; }

        public double getPrecio() { return precio; }
        public void setPrecio(double precio) { this.precio = precio; }

        public double getSubtotal() { return subtotal; }
        public void setSubtotal(double subtotal) { this.subtotal = subtotal; }

        public String getTipoIgv() { return tipoIgv; }
        public void setTipoIgv(String tipoIgv) { this.tipoIgv = tipoIgv; }
    }

    private BeanVenta venta;
    private String cajero;
    private ArrayList<Linea> lineas = new ArrayList<>();
    private double opGravada;
    private double opExonerada;

    public BeanVenta getVenta() { return venta; }
    public void setVenta(BeanVenta venta) { this.venta = venta; }

    public String getCajero() { return cajero; }
    public void setCajero(String cajero) { this.cajero = cajero; }

    public ArrayList<Linea> getLineas() { return lineas; }
    public void setLineas(ArrayList<Linea> lineas) { this.lineas = lineas; }

    public double getOpGravada() { return opGravada; }
    public void setOpGravada(double opGravada) { this.opGravada = opGravada; }

    public double getOpExonerada() { return opExonerada; }
    public void setOpExonerada(double opExonerada) { this.opExonerada = opExonerada; }
}
