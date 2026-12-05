package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import bean.BeanLote;

public class Sql_Lote {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Lote.class.getName());


    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Lote.class.getName());

    Conexion con = new Conexion();

    // LISTAR

    public ArrayList<BeanLote> listarLotes() {

        ArrayList<BeanLote> lista =
                new ArrayList<BeanLote>();

        String sql =
        "SELECT l.*, p.nombreProducto "
        + "FROM lote l "
        + "INNER JOIN producto p "
        + "ON l.idProducto = p.idProducto "
        + "ORDER BY l.fechaVencimiento ASC";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while(rs.next()) {
                lista.add(mapearLote(rs));
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Lote", e);
        }

        return lista;
    }

    // REGISTRAR

    public void registrarLote(BeanLote l) {

        // 1. Insertar el lote
        String sqlLote =
        "INSERT INTO lote("
        + "idProducto,"
        + "cantidad,"
        + "fechaIngreso,"
        + "fechaVencimiento)"
        + " VALUES(?,?,?,?)";

        // 2. Actualizar stock del producto
        String sqlStock =
        "UPDATE producto SET stock = stock + ? "
        + "WHERE idProducto = ?";

        try (Connection cn = con.conectar()) {

            try (PreparedStatement ps = cn.prepareStatement(sqlLote)) {
                ps.setInt(1, l.getIdProducto());
                ps.setInt(2, l.getCantidad());
                ps.setString(3, l.getFechaIngreso());
                ps.setString(4, l.getFechaVencimiento());
                ps.executeUpdate();
            }

            try (PreparedStatement psStock = cn.prepareStatement(sqlStock)) {
                psStock.setInt(1, l.getCantidad());
                psStock.setInt(2, l.getIdProducto());
                psStock.executeUpdate();
            }

        } catch(Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Lote", e);
        }
    }

    // PRODUCTOS PROXIMOS A VENCER

    public ArrayList<BeanLote> productosPorVencer() {

        ArrayList<BeanLote> lista =
                new ArrayList<BeanLote>();

        String sql =
        "SELECT l.*, p.nombreProducto "
        + "FROM lote l "
        + "INNER JOIN producto p "
        + "ON l.idProducto = p.idProducto "
        + "WHERE l.fechaVencimiento "
        + "BETWEEN CURDATE() "
        + "AND DATE_ADD(CURDATE(), INTERVAL 7 DAY) "
        + "ORDER BY l.fechaVencimiento ASC";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while(rs.next()) {
                lista.add(mapearLote(rs));
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Lote", e);
        }

        return lista;
    }

    // DESCONTAR STOCK POR LOTES (FEFO: primero el que vence antes)

    public void descontarStockFEFO(int idProducto, int cantidadVendida) {

        // 1. Traer los lotes de este producto con cantidad > 0,
        //    ordenados por fecha de vencimiento ascendente (FEFO)
        String sqlSelect =
                "SELECT idLote, cantidad " +
                "FROM lote " +
                "WHERE idProducto = ? " +
                "AND cantidad > 0 " +
                "ORDER BY fechaVencimiento ASC";

        String sqlUpdate =
                "UPDATE lote SET cantidad = cantidad - ? " +
                "WHERE idLote = ?";

        try (Connection cn = con.conectar();
             PreparedStatement psSelect = cn.prepareStatement(sqlSelect)) {

            psSelect.setInt(1, idProducto);

            int pendiente = cantidadVendida;

            try (ResultSet rs = psSelect.executeQuery()) {

                // 2. Recorrer lote por lote, descontando hasta cubrir
                //    la cantidad vendida
                while (rs.next() && pendiente > 0) {

                    int idLote = rs.getInt("idLote");
                    int cantidadLote = rs.getInt("cantidad");

                    int aDescontar = Math.min(cantidadLote, pendiente);

                    try (PreparedStatement psUpdate = cn.prepareStatement(sqlUpdate)) {
                        psUpdate.setInt(1, aDescontar);
                        psUpdate.setInt(2, idLote);
                        psUpdate.executeUpdate();
                    }

                    pendiente -= aDescontar;
                }
            }

            // Si "pendiente" queda mayor a 0 significa que se vendio
            // mas de lo que hay registrado en lotes (inconsistencia
            // entre stock total y suma de lotes). No se lanza error
            // para no bloquear la venta, pero queda como aviso en consola.
            if (pendiente > 0) {
                LOG.warning(
                    "ADVERTENCIA: No hay suficientes lotes registrados para "
                    + "el producto " + idProducto + ". Faltaron "
                    + pendiente + " unidades por descontar de lotes.");
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Lote", e);
        }
    }

    public ArrayList<BeanLote> listarLotesPaginado(int offset, int limite) {

        ArrayList<BeanLote> lista = new ArrayList<>();

        String sql =
            "SELECT l.*, p.nombreProducto " +
            "FROM lote l " +
            "INNER JOIN producto p " +
            "ON l.idProducto = p.idProducto " +
            "ORDER BY l.fechaVencimiento ASC " +
            "LIMIT ? OFFSET ?";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, limite);
            ps.setInt(2, offset);

            try (ResultSet rs = ps.executeQuery()) {
                while(rs.next()) {
                    lista.add(mapearLote(rs));
                }
            }

        } catch(Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Lote", e);
        }

        return lista;
    }

    public int contarLotes() {

        int total = 0;

        String sql = "SELECT COUNT(*) FROM lote";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if(rs.next()) {
                total = rs.getInt(1);
            }

        } catch(Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Lote", e);
        }

        return total;
    }

    // LOTES DE UN PRODUCTO PUNTUAL (para el combo del Ajuste de Inventario)
    public ArrayList<BeanLote> listarLotesPorProducto(int idProducto) {

        ArrayList<BeanLote> lista = new ArrayList<>();

        String sql =
            "SELECT l.*, p.nombreProducto " +
            "FROM lote l " +
            "INNER JOIN producto p ON l.idProducto = p.idProducto " +
            "WHERE l.idProducto = ? " +
            "ORDER BY l.fechaVencimiento ASC";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, idProducto);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearLote(rs));
                }
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Lote", e);
        }

        return lista;
    }

    // BUSCAR UN LOTE PUNTUAL POR ID (fuente de verdad server-side,
    // no se confia en el stockSistema que mande el formulario)
    public BeanLote buscarLote(int idLote) {

        BeanLote l = null;

        String sql =
            "SELECT l.*, p.nombreProducto " +
            "FROM lote l " +
            "INNER JOIN producto p ON l.idProducto = p.idProducto " +
            "WHERE l.idLote = ?";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, idLote);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    l = mapearLote(rs);
                }
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Lote", e);
        }

        return l;
    }

    // Convierte la fila actual del ResultSet en un BeanLote.
    // Antes este mismo mapeo estaba copiado en cada metodo de consulta.
    private BeanLote mapearLote(ResultSet rs) throws SQLException {

        BeanLote l = new BeanLote();
        l.setIdLote(rs.getInt("idLote"));
        l.setIdProducto(rs.getInt("idProducto"));
        l.setNombreProducto(rs.getString("nombreProducto"));
        l.setCantidad(rs.getInt("cantidad"));
        l.setFechaIngreso(rs.getString("fechaIngreso"));
        l.setFechaVencimiento(rs.getString("fechaVencimiento"));
        return l;
    }
}
