package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import bean.BeanComprobante;
import bean.BeanVenta;

public class Sql_Comprobante {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Comprobante.class.getName());


    Conexion con = new Conexion();

    /**
     * Carga el comprobante de una venta.
     * @return el comprobante, o null si la venta no existe.
     */
    public BeanComprobante obtener(int idVenta) {

        BeanComprobante c = null;

        try (Connection cn = con.conectar()) {

            // ── CABECERA: venta + nombre del cajero ─────────
            try (PreparedStatement ps = cn.prepareStatement(
                    "SELECT v.*, u.nombre AS cajero "
                  + "FROM venta v "
                  + "LEFT JOIN usuario u ON u.idUsuario = v.idUsuario "
                  + "WHERE v.idVenta = ?")) {

                ps.setInt(1, idVenta);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        BeanVenta v = new BeanVenta();
                        v.setIdVenta(rs.getInt("idVenta"));
                        v.setFechaVenta(rs.getString("fechaVenta"));
                        v.setHoraVenta(rs.getString("horaVenta"));
                        v.setTotal(rs.getDouble("total"));
                        v.setIgv(rs.getDouble("igv"));
                        v.setMetodoPago(rs.getString("metodoPago"));
                        v.setVuelto(rs.getDouble("vuelto"));
                        v.setIdUsuario(rs.getInt("idUsuario"));
                        v.setTipoComprobante(rs.getString("tipoComprobante"));
                        v.setSerie(rs.getString("serie"));
                        v.setNumero(rs.getInt("numero"));
                        v.setClienteDocumento(rs.getString("clienteDocumento"));
                        v.setClienteNombre(rs.getString("clienteNombre"));
                        v.setClienteDireccion(rs.getString("clienteDireccion"));
                        v.setReferenciaPago(rs.getString("referenciaPago"));

                        c = new BeanComprobante();
                        c.setVenta(v);
                        c.setCajero(rs.getString("cajero"));
                    }
                }
            }

            // ── DETALLE: productos de la venta ──────────────
            if (c != null) {

                try (PreparedStatement psD = cn.prepareStatement(
                        "SELECT d.cantidad, d.precio, d.subtotal, "
                      + "p.nombreProducto, p.tipoIgv "
                      + "FROM detalle_venta d "
                      + "JOIN producto p ON p.idProducto = d.idProducto "
                      + "WHERE d.idVenta = ? "
                      + "ORDER BY d.idDetalle")) {

                    psD.setInt(1, idVenta);

                    try (ResultSet rsD = psD.executeQuery()) {

                        double gravada = 0;
                        double exonerada = 0;

                        while (rsD.next()) {

                            BeanComprobante.Linea l = new BeanComprobante.Linea();
                            l.setCantidad(rsD.getInt("cantidad"));
                            l.setDescripcion(rsD.getString("nombreProducto"));
                            l.setPrecio(rsD.getDouble("precio"));
                            l.setSubtotal(rsD.getDouble("subtotal"));
                            l.setTipoIgv(rsD.getString("tipoIgv"));
                            c.getLineas().add(l);

                            // Misma regla que usa el registro de venta
                            if ("GRAVADO".equals(l.getTipoIgv())) {
                                gravada += l.getSubtotal();
                            } else {
                                exonerada += l.getSubtotal();
                            }
                        }

                        c.setOpGravada(Math.round(gravada * 100.0) / 100.0);
                        c.setOpExonerada(Math.round(exonerada * 100.0) / 100.0);
                    }
                }
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Comprobante", e);
        }

        return c;
    }
}
