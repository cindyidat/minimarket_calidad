package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class Sql_Dashboard {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Dashboard.class.getName());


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

    // ==========================
    // VENTAS DE HOY
    // ==========================

    public int ventasHoy() {
        return contarEntero("SELECT COUNT(*) FROM venta WHERE fechaVenta = CURDATE()");
    }

    public double montoVentasHoy() {
        return sumarDecimal("SELECT IFNULL(SUM(total),0) FROM venta WHERE fechaVenta = CURDATE()");
    }

    // ==========================
    // VENTAS POR MES (año indicado)
    // Devuelve 12 posiciones: [0]=enero ... [11]=diciembre
    // ==========================

    public double[] ventasPorMes(int anio) {

        double[] meses = new double[12];

        String sql =
            "SELECT MONTH(fechaVenta), IFNULL(SUM(total),0) " +
            "FROM venta " +
            "WHERE YEAR(fechaVenta) = ? " +
            "GROUP BY MONTH(fechaVenta)";

        try (Connection con = cn.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, anio);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int mes = rs.getInt(1);
                    if (mes >= 1 && mes <= 12) {
                        meses[mes - 1] = rs.getDouble(2);
                    }
                }
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Dashboard", e);
        }

        return meses;
    }

    // ==========================
    // ESTADO DEL INVENTARIO
    // [0] = disponibles  (stock > stockMinimo)
    // [1] = stock bajo   (0 < stock <= stockMinimo)
    // [2] = sin stock    (stock = 0)
    // ==========================

    public int[] estadoInventario() {

        int[] estado = new int[3];

        String sql =
            "SELECT " +
            "IFNULL(SUM(stock > stockMinimo),0), " +
            "IFNULL(SUM(stock > 0 AND stock <= stockMinimo),0), " +
            "IFNULL(SUM(stock <= 0),0) " +
            "FROM producto";

        try (Connection con = cn.conectar();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                estado[0] = rs.getInt(1);
                estado[1] = rs.getInt(2);
                estado[2] = rs.getInt(3);
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Dashboard", e);
        }

        return estado;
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
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Dashboard", e);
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
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Dashboard", e);
        }

        return total;
    }
}
