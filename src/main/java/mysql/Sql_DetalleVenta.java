package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;

import bean.BeanDetalleVenta;

public class Sql_DetalleVenta {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_DetalleVenta.class.getName());


    Conexion con = new Conexion();

    public void registrarDetalle(
            BeanDetalleVenta d) {

        String sql =
        "INSERT INTO detalle_venta("
        + "idVenta,"
        + "idProducto,"
        + "cantidad,"
        + "precio,"
        + "subtotal)"
        + " VALUES(?,?,?,?,?)";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(
                    1,
                    d.getIdVenta());

            ps.setInt(
                    2,
                    d.getIdProducto());

            ps.setInt(
                    3,
                    d.getCantidad());

            ps.setDouble(
                    4,
                    d.getPrecio());

            ps.setDouble(
                    5,
                    d.getSubtotal());

            ps.executeUpdate();

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_DetalleVenta", e);
        }
    }
}
