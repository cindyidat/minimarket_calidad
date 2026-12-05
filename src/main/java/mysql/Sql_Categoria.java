package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

import bean.BeanCategoria;

public class Sql_Categoria {

    Conexion con = new Conexion();

    // LISTAR CATEGORIAS

    public ArrayList<BeanCategoria> listarCategorias() {

        ArrayList<BeanCategoria> lista =
                new ArrayList<BeanCategoria>();

        Connection cn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            cn = con.conectar();

            String sql =
                    "SELECT * FROM categoria";

            ps = cn.prepareStatement(sql);

            rs = ps.executeQuery();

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

            e.printStackTrace();

        } finally {

            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (cn != null) cn.close(); } catch (Exception e) {}
        }

        return lista;
    }

    // BUSCAR CATEGORIA

    public BeanCategoria buscarCategoria(
            int id) {

        BeanCategoria c =
                new BeanCategoria();

        Connection cn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            cn = con.conectar();

            String sql =
                    "SELECT * FROM categoria "
                    + "WHERE idCategoria=?";

            ps = cn.prepareStatement(sql);

            ps.setInt(1, id);

            rs = ps.executeQuery();

            if(rs.next()) {

                c.setIdCategoria(
                        rs.getInt("idCategoria"));

                c.setNombreCategoria(
                        rs.getString("nombreCategoria"));
            }

        } catch(Exception e) {

            e.printStackTrace();

        } finally {

            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (cn != null) cn.close(); } catch (Exception e) {}
        }

        return c;
    }

    // REGISTRAR

    public void registrarCategoria(
            BeanCategoria c) {

        Connection cn = null;
        PreparedStatement ps = null;

        try {

            cn = con.conectar();

            String sql =
                    "INSERT INTO categoria(nombreCategoria) "
                    + "VALUES(?)";

            ps = cn.prepareStatement(sql);

            ps.setString(
                    1,
                    c.getNombreCategoria());

            ps.executeUpdate();

        } catch(Exception e) {

            e.printStackTrace();

        } finally {

            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (cn != null) cn.close(); } catch (Exception e) {}
        }
    }

    // ACTUALIZAR

    public void actualizarCategoria(
            BeanCategoria c) {

        Connection cn = null;
        PreparedStatement ps = null;

        try {

            cn = con.conectar();

            String sql =
                    "UPDATE categoria "
                    + "SET nombreCategoria=? "
                    + "WHERE idCategoria=?";

            ps = cn.prepareStatement(sql);

            ps.setString(
                    1,
                    c.getNombreCategoria());

            ps.setInt(
                    2,
                    c.getIdCategoria());

            ps.executeUpdate();

        } catch(Exception e) {

            e.printStackTrace();

        } finally {

            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (cn != null) cn.close(); } catch (Exception e) {}
        }
    }

    // ELIMINAR

    public void eliminarCategoria(
            int id) {

        Connection cn = null;
        PreparedStatement ps = null;

        try {

            cn = con.conectar();

            String sql =
                    "DELETE FROM categoria "
                    + "WHERE idCategoria=?";

            ps = cn.prepareStatement(sql);

            ps.setInt(1, id);

            ps.executeUpdate();

        } catch(Exception e) {

            e.printStackTrace();

        } finally {

            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (cn != null) cn.close(); } catch (Exception e) {}
        }
    }

}