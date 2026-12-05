package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.ResultSet;
import java.util.ArrayList;

import bean.BeanProveedor;

public class Sql_Proveedor {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Sql_Proveedor.class.getName());


    Conexion con = new Conexion();

    // LISTAR

    public ArrayList<BeanProveedor> listarProveedores() {

        ArrayList<BeanProveedor> lista =
                new ArrayList<BeanProveedor>();

        String sql =
                "SELECT * FROM proveedor";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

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

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Proveedor", e);
        }

        return lista;
    }

    // REGISTRAR

    public void registrarProveedor(
            BeanProveedor p) {

        String sql =
        "INSERT INTO proveedor("
        + "razonSocial,"
        + "ruc,"
        + "direccion,"
        + "telefono)"
        + " VALUES(?,?,?,?)";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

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

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Proveedor", e);
        }
    }

    // BUSCAR

    public BeanProveedor buscarProveedor(
            int id) {

        BeanProveedor p =
                new BeanProveedor();

        String sql =
                "SELECT * FROM proveedor "
                + "WHERE idProveedor=?";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {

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
            }

        } catch(Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Proveedor", e);
        }

        return p;
    }

    // ACTUALIZAR

    public void actualizarProveedor(
            BeanProveedor p) {

        String sql =
        "UPDATE proveedor SET "
        + "razonSocial=?,"
        + "ruc=?,"
        + "direccion=?,"
        + "telefono=? "
        + "WHERE idProveedor=?";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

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

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Proveedor", e);
        }
    }

    // ELIMINAR
    // Devuelve true si se eliminó correctamente.
    // Devuelve false si no se pudo eliminar porque el proveedor
    // tiene productos asociados (restricción de llave foránea).

    public boolean eliminarProveedor(
            int id) {

        boolean eliminado = false;

        String sql =
                "DELETE FROM proveedor "
                + "WHERE idProveedor=?";

        try (Connection cn = con.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, id);

            ps.executeUpdate();

            eliminado = true;

        } catch (SQLIntegrityConstraintViolationException e) {

            // El proveedor tiene productos asociados, no se puede eliminar.
            eliminado = false;

        } catch (Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Sql_Proveedor", e);
            eliminado = false;
        }

        return eliminado;
    }
}
