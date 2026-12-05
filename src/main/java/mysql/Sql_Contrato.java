package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import bean.BeanContrato;

public class Sql_Contrato {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Contrato.class.getName());


    Conexion con = new Conexion();

    // LISTAR HISTORIAL DE CONTRATOS DE UN TRABAJADOR

    public ArrayList<BeanContrato> listarContratosPorUsuario(int idUsuario) {

        ArrayList<BeanContrato> lista =
                new ArrayList<BeanContrato>();

        String sql =
                "SELECT * FROM contrato "
                + "WHERE idUsuario=? "
                + "ORDER BY fechaInicio DESC";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, idUsuario);

            try (ResultSet rs = ps.executeQuery()) {

                while(rs.next()) {
                    lista.add(mapearContrato(rs));
                }
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Contrato", e);
        }

        return lista;
    }

    // BUSCAR CONTRATO VIGENTE DE UN TRABAJADOR

    public BeanContrato buscarContratoVigente(int idUsuario) {

        BeanContrato c = null;

        String sql =
                "SELECT * FROM contrato "
                + "WHERE idUsuario=? "
                + "AND estado='VIGENTE' "
                + "LIMIT 1";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, idUsuario);

            try (ResultSet rs = ps.executeQuery()) {

                if(rs.next()) {
                    c = mapearContrato(rs);
                }
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Contrato", e);
        }

        return c;
    }

    // CERRAR CONTRATO VIGENTE (lo marca como FINALIZADO)

    public void cerrarContratoVigente(int idUsuario, String fechaFin) {

        String sql =
                "UPDATE contrato SET "
                + "estado='FINALIZADO', "
                + "fechaFin=? "
                + "WHERE idUsuario=? "
                + "AND estado='VIGENTE'";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setString(1, fechaFin);
            ps.setInt(2, idUsuario);

            ps.executeUpdate();

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Contrato", e);
        }
    }

    // REGISTRAR NUEVO CONTRATO (cierra el anterior y crea uno nuevo VIGENTE)

    public void registrarContrato(BeanContrato c) {

        try {

            // 1. Cerrar el contrato vigente anterior (si existe)
            cerrarContratoVigente(
                    c.getIdUsuario(),
                    c.getFechaInicio());

            // 2. Insertar el nuevo contrato como VIGENTE
            String sql =
                    "INSERT INTO contrato("
                    + "idUsuario,"
                    + "tipoContrato,"
                    + "sueldo,"
                    + "fechaInicio,"
                    + "estado)"
                    + " VALUES(?,?,?,?,'VIGENTE')";

            try (Connection cn = con.conectar();
                 PreparedStatement ps = cn.prepareStatement(sql)) {

                ps.setInt(1, c.getIdUsuario());
                ps.setString(2, c.getTipoContrato());
                ps.setDouble(3, c.getSueldo());
                ps.setString(4, c.getFechaInicio());

                ps.executeUpdate();
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Contrato", e);
        }
    }

    // Convierte la fila actual del ResultSet en un BeanContrato.
    // Antes este mismo mapeo estaba copiado en cada metodo de consulta.
    private BeanContrato mapearContrato(ResultSet rs) throws java.sql.SQLException {

        BeanContrato c = new BeanContrato();

        c.setIdContrato(
                rs.getInt("idContrato"));

        c.setIdUsuario(
                rs.getInt("idUsuario"));

        c.setTipoContrato(
                rs.getString("tipoContrato"));

        c.setSueldo(
                rs.getDouble("sueldo"));

        c.setFechaInicio(
                rs.getString("fechaInicio"));

        c.setFechaFin(
                rs.getString("fechaFin"));

        c.setEstado(
                rs.getString("estado"));

        return c;
    }
}
