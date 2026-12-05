package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import bean.BeanCategoria;

public class Sql_Categoria {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Categoria.class.getName());


    Conexion con = new Conexion();

    // LISTAR CATEGORIAS

    public ArrayList<BeanCategoria> listarCategorias() {

        ArrayList<BeanCategoria> lista =
                new ArrayList<BeanCategoria>();

        String sql =
                "SELECT * FROM categoria";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while(rs.next()) {

                BeanCategoria c =
                        new BeanCategoria();

                c.setIdCategoria(
                        rs.getInt("idCategoria"));

                c.setNombreCategoria(
                        rs.getString("nombreCategoria"));

                lista.add(c);
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Categoria", e);
        }

        return lista;
    }

    // BUSCAR CATEGORIA

    public BeanCategoria buscarCategoria(
            int id) {

        BeanCategoria c =
                new BeanCategoria();

        String sql =
                "SELECT * FROM categoria "
                + "WHERE idCategoria=?";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {

                if(rs.next()) {

                    c.setIdCategoria(
                            rs.getInt("idCategoria"));

                    c.setNombreCategoria(
                            rs.getString("nombreCategoria"));
                }
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Categoria", e);
        }

        return c;
    }

    // REGISTRAR

    public void registrarCategoria(
            BeanCategoria c) {

        String sql =
                "INSERT INTO categoria(nombreCategoria) "
                + "VALUES(?)";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setString(
                    1,
                    c.getNombreCategoria());

            ps.executeUpdate();

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Categoria", e);
        }
    }

    // ACTUALIZAR

    public void actualizarCategoria(
            BeanCategoria c) {

        String sql =
                "UPDATE categoria "
                + "SET nombreCategoria=? "
                + "WHERE idCategoria=?";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setString(
                    1,
                    c.getNombreCategoria());

            ps.setInt(
                    2,
                    c.getIdCategoria());

            ps.executeUpdate();

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Categoria", e);
        }
    }

    // ELIMINAR

    public void eliminarCategoria(
            int id) {

        String sql =
                "DELETE FROM categoria "
                + "WHERE idCategoria=?";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, id);

            ps.executeUpdate();

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Categoria", e);
        }
    }

}
