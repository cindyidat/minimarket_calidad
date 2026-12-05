package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class Sql_Dashboard {

    Conexion cn = new Conexion();

    public int totalProductos() {
        return contarEntero("SELECT COUNT(*) FROM producto");
    }

    public int totalProveedores() {
        return contarEntero("SELECT COUNT(*) FROM proveedor");
    }

    public int totalUsuarios() {
        return contarEntero("SELECT COUNT(*) FROM usuario");
    }

    public int totalVentas() {
        return contarEntero("SELECT COUNT(*) FROM venta");
    }

    public double montoVendido() {
        return sumarDecimal("SELECT IFNULL(SUM(total),0) FROM venta");
    }

    public int stockBajo() {
        return contarEntero(
            "SELECT COUNT(*) " +
            "FROM producto " +
            "WHERE stock <= stockMinimo");
    }

    // ==========================
    // PRODUCTOS POR VENCER
    // ==========================

    public int productosPorVencer() {
        return contarEntero(
            "SELECT COUNT(*) " +
            "FROM lote " +
            "WHERE fechaVencimiento " +
            "BETWEEN CURDATE() " +
            "AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)");
    }

    // ==========================
    // PRODUCTOS VENCIDOS
    // ==========================

    public int productosVencidos() {
        return contarEntero(
            "SELECT COUNT(*) " +
            "FROM lote " +
            "WHERE fechaVencimiento < CURDATE()");
    }

    // ==========================
    // TOTAL DE NOTIFICACIONES
    // ==========================

    public int totalNotificaciones() {

        return stockBajo()
                + productosPorVencer()
                + productosVencidos();
    }

    // Ejecuta una consulta que devuelve un solo número entero (COUNT).
    // Antes cada metodo repetia la misma conexion y el mismo cierre.
    private int contarEntero(String sql) {

        int total = 0;

        try (Connection con = cn.conectar();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                total = rs.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return total;
    }

    // Igual que contarEntero, pero para una suma (valor decimal).
    private double sumarDecimal(String sql) {

        double total = 0;

        try (Connection con = cn.conectar();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                total = rs.getDouble(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return total;
    }
}
