package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import bean.BeanAjusteInventario;

public class Sql_AjusteInventario {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_AjusteInventario.class.getName());


    Conexion con = new Conexion();

    // ── REGISTRAR AJUSTE ─────────────────────────────────────────────────────
    // Inserta el registro historico, corrige el lote puntual y ajusta
    // el stock total del producto SUMANDO la diferencia (no sobreescribiendo).
    public void registrarAjuste(BeanAjusteInventario a) {

        try (Connection cn = con.conectar()) {

            // 1. Guardar el historial del ajuste
            String sqlInsert =
                "INSERT INTO ajuste_inventario(" +
                "  idLote, idProducto, stockSistema, stockFisico," +
                "  diferencia, motivo, supervisorAut, usuarioRegistra, fechaAjuste" +
                ") VALUES (?,?,?,?,?,?,?,?,NOW())";

            try (PreparedStatement psInsert = cn.prepareStatement(sqlInsert)) {
                psInsert.setInt   (1, a.getIdLote());
                psInsert.setInt   (2, a.getIdProducto());
                psInsert.setInt   (3, a.getStockSistema());
                psInsert.setInt   (4, a.getStockFisico());
                psInsert.setInt   (5, a.getDiferencia());
                psInsert.setString(6, a.getMotivo());
                psInsert.setString(7, a.getSupervisorAut());
                psInsert.setString(8, a.getUsuarioRegistra());
                psInsert.executeUpdate();
            }

            // 2. Corregir el LOTE puntual con el conteo fisico real
            String sqlLote =
                "UPDATE lote SET cantidad = ? WHERE idLote = ?";

            try (PreparedStatement psLote = cn.prepareStatement(sqlLote)) {
                psLote.setInt(1, a.getStockFisico());
                psLote.setInt(2, a.getIdLote());
                psLote.executeUpdate();
            }

            // 3. Ajustar el stock TOTAL del producto sumando la diferencia
            //    (no se sobreescribe, porque el producto puede tener mas lotes)
            String sqlProducto =
                "UPDATE producto SET stock = stock + ? WHERE idProducto = ?";

            try (PreparedStatement psProducto = cn.prepareStatement(sqlProducto)) {
                psProducto.setInt(1, a.getDiferencia());
                psProducto.setInt(2, a.getIdProducto());
                psProducto.executeUpdate();
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_AjusteInventario", e);
        }
    }

    // ── LISTAR HISTORIAL ─────────────────────────────────────────────────────
    public ArrayList<BeanAjusteInventario> listarAjustes() {

        ArrayList<BeanAjusteInventario> lista = new ArrayList<>();

        String sql =
            "SELECT a.*, p.nombreProducto, l.fechaVencimiento AS fechaVencimientoLote " +
            "FROM ajuste_inventario a " +
            "INNER JOIN producto p ON a.idProducto = p.idProducto " +
            "INNER JOIN lote l ON a.idLote = l.idLote " +
            "ORDER BY a.fechaAjuste DESC";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                BeanAjusteInventario a = new BeanAjusteInventario();
                a.setIdAjuste            (rs.getInt   ("idAjuste"));
                a.setIdLote              (rs.getInt   ("idLote"));
                a.setIdProducto          (rs.getInt   ("idProducto"));
                a.setNombreProducto      (rs.getString("nombreProducto"));
                a.setFechaVencimientoLote(rs.getString("fechaVencimientoLote"));
                a.setStockSistema        (rs.getInt   ("stockSistema"));
                a.setStockFisico         (rs.getInt   ("stockFisico"));
                a.setDiferencia          (rs.getInt   ("diferencia"));
                a.setMotivo              (rs.getString("motivo"));
                a.setSupervisorAut       (rs.getString("supervisorAut"));
                a.setUsuarioRegistra     (rs.getString("usuarioRegistra"));
                a.setFechaAjuste         (rs.getString("fechaAjuste"));
                lista.add(a);
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_AjusteInventario", e);
        }

        return lista;
    }
}
