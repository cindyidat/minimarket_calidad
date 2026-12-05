package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import bean.BeanMerma;

public class Sql_Merma {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Merma.class.getName());


    Conexion con = new Conexion();

    // LISTAR

    public ArrayList<BeanMerma> listarMermas() {

        ArrayList<BeanMerma> lista =
                new ArrayList<BeanMerma>();

        String sql =
                "SELECT m.*, p.nombreProducto " +
                "FROM merma m " +
                "LEFT JOIN producto p ON m.idProducto = p.idProducto";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while(rs.next()) {

                BeanMerma m =
                        new BeanMerma();

                m.setIdMerma(
                        rs.getInt("idMerma"));

                m.setIdProducto(
                        rs.getInt("idProducto"));

                m.setCantidad(
                        rs.getInt("cantidad"));

                m.setMotivo(
                        rs.getString("motivo"));

                m.setFecha(
                        rs.getString("fecha"));

                m.setNombreProducto(
                        rs.getString("nombreProducto"));

                lista.add(m);
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Merma", e);
        }

        return lista;
    }

    // REGISTRAR

    public void registrarMerma(BeanMerma m) {

        try {

            String sql =
            "INSERT INTO merma("
            + "idProducto,"
            + "cantidad,"
            + "motivo,"
            + "fecha)"
            + " VALUES(?,?,?,?)";

            try (Connection cn = con.conectar();
                 PreparedStatement ps = cn.prepareStatement(sql)) {

                ps.setInt(1,
                        m.getIdProducto());

                ps.setInt(2,
                        m.getCantidad());

                ps.setString(3,
                        m.getMotivo());

                ps.setString(4,
                        m.getFecha());

                ps.executeUpdate();
            }

            // DESCONTAR STOCK DEL PRODUCTO (solo si la merma se registro)
            Sql_Producto sqlProducto =
                    new Sql_Producto();

            sqlProducto.restarStockPorMerma(
                    m.getIdProducto(),
                    m.getCantidad());

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Merma", e);
        }
    }
}
