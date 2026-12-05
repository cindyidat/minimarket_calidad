package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import bean.BeanAuditoria;

public class Sql_Auditoria {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Auditoria.class.getName());


    Conexion con = new Conexion();

    public void registrar(String usuario, String accion) {

        String sql = "INSERT INTO auditoria (usuario, accion, fecha) "
                   + "VALUES (?, ?, NOW())";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setString(1, usuario);
            ps.setString(2, accion);
            ps.executeUpdate();

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Auditoria", e);
        }
    }

    public ArrayList<BeanAuditoria> listarAuditoria() {

        ArrayList<BeanAuditoria> lista = new ArrayList<>();

        String sql = "SELECT * FROM auditoria ORDER BY fecha DESC";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                BeanAuditoria a = new BeanAuditoria();
                a.setIdAuditoria(rs.getInt("idAuditoria"));
                a.setUsuario(rs.getString("usuario"));
                a.setAccion(rs.getString("accion"));
                a.setFecha(rs.getString("fecha"));
                lista.add(a);
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Auditoria", e);
        }

        return lista;
    }

    public int contarAuditoria() {

        int total = 0;

        String sql = "SELECT COUNT(*) FROM auditoria";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                total = rs.getInt(1);
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Auditoria", e);
        }

        return total;
    }

    public ArrayList<BeanAuditoria> listarAuditoriaPaginado(int offset, int filas) {

        ArrayList<BeanAuditoria> lista = new ArrayList<>();

        String sql = "SELECT * FROM auditoria ORDER BY fecha DESC LIMIT ? OFFSET ?";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, filas);
            ps.setInt(2, offset);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    BeanAuditoria a = new BeanAuditoria();
                    a.setIdAuditoria(rs.getInt("idAuditoria"));
                    a.setUsuario(rs.getString("usuario"));
                    a.setAccion(rs.getString("accion"));
                    a.setFecha(rs.getString("fecha"));
                    lista.add(a);
                }
            }

        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Auditoria", e);
        }

        return lista;
    }
}
