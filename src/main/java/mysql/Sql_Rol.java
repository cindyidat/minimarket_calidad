package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import bean.BeanRol;

public class Sql_Rol {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Rol.class.getName());


    Conexion con = new Conexion();

    // LISTAR ROLES

    public ArrayList<BeanRol> listarRoles() {

        ArrayList<BeanRol> lista =
                new ArrayList<BeanRol>();

        String sql =
                "SELECT * FROM rol";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while(rs.next()) {

                BeanRol r =
                        new BeanRol();

                r.setIdRol(
                        rs.getInt("idRol"));

                r.setNombreRol(
                        rs.getString("nombreRol"));

                lista.add(r);
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Rol", e);
        }

        return lista;
    }
}
