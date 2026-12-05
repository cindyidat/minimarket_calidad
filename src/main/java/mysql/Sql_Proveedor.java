package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.ResultSet;
import java.util.ArrayList;

import bean.BeanProveedor;

public class Sql_Proveedor {

    Conexion con = new Conexion();

    // LISTAR

    public ArrayList<BeanProveedor> listarProveedores() {

        ArrayList<BeanProveedor> lista =
                new ArrayList<BeanProveedor>();

        Connection cn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            cn = con.conectar();

            String sql =
                    "SELECT * FROM proveedor";

            ps = cn.prepareStatement(sql);

            rs = ps.executeQuery();

            while(rs.next()) {

                BeanProveedor p =
                        new BeanProveedor();

                p.setIdProveedor(
                        rs.getInt("idProveedor"));

                p.setRazonSocial(
                        rs.getString("razonSocial"));

                p.setRuc(
                        rs.getString("ruc"));

                p.setDireccion(
                        rs.getString("direccion"));

                p.setTelefono(
                        rs.getString("telefono"));

                lista.add(p);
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

    // REGISTRAR

    public void registrarProveedor(
            BeanProveedor p) {

        Connection cn = null;
        PreparedStatement ps = null;

        try {

            cn = con.conectar();

            String sql =
            "INSERT INTO proveedor("
            + "razonSocial,"
            + "ruc,"
            + "direccion,"
            + "telefono)"
            + " VALUES(?,?,?,?)";

            ps = cn.prepareStatement(sql);

            ps.setString(1,
                    p.getRazonSocial());

            ps.setString(2,
                    p.getRuc());

            ps.setString(3,
                    p.getDireccion());

            ps.setString(4,
                    p.getTelefono());

            ps.executeUpdate();

        } catch(Exception e) {

            e.printStackTrace();

        } finally {

            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (cn != null) cn.close(); } catch (Exception e) {}
        }
    }

    // BUSCAR

    public BeanProveedor buscarProveedor(
            int id) {

        BeanProveedor p =
                new BeanProveedor();

        Connection cn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            cn = con.conectar();

            String sql =
                    "SELECT * FROM proveedor "
                    + "WHERE idProveedor=?";

            ps = cn.prepareStatement(sql);

            ps.setInt(1, id);

            rs = ps.executeQuery();

            if(rs.next()) {

                p.setIdProveedor(
                        rs.getInt("idProveedor"));

                p.setRazonSocial(
                        rs.getString("razonSocial"));

                p.setRuc(
                        rs.getString("ruc"));

                p.setDireccion(
                        rs.getString("direccion"));

                p.setTelefono(
                        rs.getString("telefono"));
            }

        } catch(Exception e) {

            e.printStackTrace();

        } finally {

            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (cn != null) cn.close(); } catch (Exception e) {}
        }

        return p;
    }

    // ACTUALIZAR

    public void actualizarProveedor(
            BeanProveedor p) {

        Connection cn = null;
        PreparedStatement ps = null;

        try {

            cn = con.conectar();

            String sql =
            "UPDATE proveedor SET "
            + "razonSocial=?,"
            + "ruc=?,"
            + "direccion=?,"
            + "telefono=? "
            + "WHERE idProveedor=?";

            ps = cn.prepareStatement(sql);

            ps.setString(1,
                    p.getRazonSocial());

            ps.setString(2,
                    p.getRuc());

            ps.setString(3,
                    p.getDireccion());

            ps.setString(4,
                    p.getTelefono());

            ps.setInt(5,
                    p.getIdProveedor());

            ps.executeUpdate();

        } catch(Exception e) {

            e.printStackTrace();

        } finally {

            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (cn != null) cn.close(); } catch (Exception e) {}
        }
    }

    // ELIMINAR
    // Devuelve true si se eliminó correctamente.
    // Devuelve false si no se pudo eliminar porque el proveedor
    // tiene productos asociados (restricción de llave foránea).

    public boolean eliminarProveedor(
            int id) {

        boolean eliminado = false;

        Connection cn = null;
        PreparedStatement ps = null;

        try {

            cn = con.conectar();

            String sql =
                    "DELETE FROM proveedor "
                    + "WHERE idProveedor=?";

            ps = cn.prepareStatement(sql);

            ps.setInt(1, id);

            ps.executeUpdate();

            eliminado = true;

        } catch (SQLIntegrityConstraintViolationException e) {

            // El proveedor tiene productos asociados, no se puede eliminar.
            eliminado = false;

        } catch (Exception e) {

            e.printStackTrace();
            eliminado = false;

        } finally {

            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (cn != null) cn.close(); } catch (Exception e) {}
        }

        return eliminado;
    }
}