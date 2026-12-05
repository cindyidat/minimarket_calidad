/*
 * ==========================================================================
 * CÓDIGO REFACTORIZADO (Semana 12)
 * Archivo : mysql/Sql_Venta.java  (solo el método registrarVentaRetornandoId)
 *
 * Motivo  : el método registrarVentaRetornandoId tenía ~100 líneas con tres
 *           consultas SQL, el INSERT y el cierre de recursos mezclados.
 *
 * Cambios : se dividió en tres métodos privados con una sola
 *           responsabilidad cada uno (obtenerSiguienteNumero, obtenerSerie,
 *           insertarVenta). Los recursos (PreparedStatement y ResultSet) ahora
 *           se cierran con try-with-resources.
 *
 * Comportamiento: IGUAL que la versión original (mismas consultas SQL, misma
 * transacción única con commit/rollback, mismo valor de retorno). Los demás
 * métodos del archivo no se tocaron.
 * ==========================================================================
 */
package mysql;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import bean.BeanVenta;

public class Sql_Venta {

    Conexion con = new Conexion();

    /**
     * Registra la venta y le asigna su comprobante (serie y número).
     *
     * La numeración es correlativa y no se repite: el contador del tipo de
     * comprobante se incrementa y la venta se guarda en la MISMA transacción.
     * Si algo falla, se revierte todo y no se consume ningún número.
     *
     * CÓDIGO REFACTORIZADO: antes este método tenía ~100 líneas con tres
     * consultas, el INSERT y el manejo de recursos mezclados. Ahora solo
     * coordina la transacción y delega cada paso en un método privado
     * (obtenerSiguienteNumero, obtenerSerie, insertarVenta).
     *
     * @return id de la venta registrada, o 0 si no se pudo registrar.
     *         Al terminar, v tiene cargados la serie y el número asignados.
     */
    public int registrarVentaRetornandoId(BeanVenta v) {

        int idVenta = 0;
        Connection cn = null;

        try {

            cn = con.conectar();
            cn.setAutoCommit(false);

            // 1) Tomar el siguiente número (la fila queda bloqueada hasta el commit,
            //    así dos cajeros a la vez nunca obtienen el mismo número)
            int numero = obtenerSiguienteNumero(cn, v.getTipoComprobante());
            String serie = obtenerSerie(cn, v.getTipoComprobante());

            // 2) Registrar la venta con su comprobante
            idVenta = insertarVenta(cn, v, serie, numero);

            cn.commit();

            v.setSerie(serie);
            v.setNumero(numero);

        } catch (Exception e) {
            e.printStackTrace();
            idVenta = 0;
            try {
                if (cn != null) cn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        } finally {
            try {
                if (cn != null) cn.close();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        }

        return idVenta;
    }

    /**
     * Incrementa el contador del tipo de comprobante y devuelve el número asignado.
     * CÓDIGO REFACTORIZADO: extraído de registrarVentaRetornandoId (misma consulta).
     */
    private int obtenerSiguienteNumero(Connection cn, String tipoComprobante)
            throws SQLException {

        try (PreparedStatement psC = cn.prepareStatement(
                "UPDATE correlativo_comprobante "
              + "SET ultimoNumero = LAST_INSERT_ID(ultimoNumero + 1) "
              + "WHERE tipoComprobante = ?")) {

            psC.setString(1, tipoComprobante);

            if (psC.executeUpdate() == 0) {
                throw new SQLException("Tipo de comprobante no configurado: "
                        + tipoComprobante);
            }
        }

        int numero = 0;
        try (PreparedStatement psN = cn.prepareStatement("SELECT LAST_INSERT_ID()");
             ResultSet rsN = psN.executeQuery()) {

            if (rsN.next()) {
                numero = rsN.getInt(1);
            }
        }

        return numero;
    }

    /**
     * Obtiene la serie configurada para el tipo de comprobante (ej. B001).
     * CÓDIGO REFACTORIZADO: extraído de registrarVentaRetornandoId (misma consulta).
     */
    private String obtenerSerie(Connection cn, String tipoComprobante)
            throws SQLException {

        String serie = null;

        try (PreparedStatement psS = cn.prepareStatement(
                "SELECT serie FROM correlativo_comprobante WHERE tipoComprobante = ?")) {

            psS.setString(1, tipoComprobante);

            try (ResultSet rsS = psS.executeQuery()) {
                if (rsS.next()) {
                    serie = rsS.getString(1);
                }
            }
        }

        return serie;
    }

    /**
     * Inserta la fila de la venta y devuelve su id (0 si no se generó).
     * CÓDIGO REFACTORIZADO: extraído de registrarVentaRetornandoId (mismo INSERT).
     */
    private int insertarVenta(Connection cn, BeanVenta v, String serie, int numero)
            throws SQLException {

        String sql =
            "INSERT INTO venta("
            + "fechaVenta,"
            + "total,"
            + "igv,"
            + "metodoPago,"
            + "vuelto,"
            + "idUsuario,"
            + "tipoComprobante,"
            + "serie,"
            + "numero,"
            + "clienteDocumento,"
            + "clienteNombre,"
            + "clienteDireccion,"
            + "horaVenta)"
            + " VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)";

        int idVenta = 0;

        try (PreparedStatement ps = cn.prepareStatement(
                sql, PreparedStatement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, v.getFechaVenta());
            ps.setDouble(2, v.getTotal());
            ps.setDouble(3, v.getIgv());
            ps.setString(4, v.getMetodoPago());
            ps.setDouble(5, v.getVuelto());
            ps.setInt(6, v.getIdUsuario());
            ps.setString(7, v.getTipoComprobante());
            ps.setString(8, serie);
            ps.setInt(9, numero);
            ps.setString(10, v.getClienteDocumento());
            ps.setString(11, v.getClienteNombre());
            ps.setString(12, v.getClienteDireccion());
            ps.setString(13, v.getHoraVenta());

            ps.executeUpdate();

            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    idVenta = rs.getInt(1);
                }
            }
        }

        return idVenta;
    }

    public ArrayList<BeanVenta> listarVentas() {

        ArrayList<BeanVenta> lista = new ArrayList<>();

        try {

            Connection cn = con.conectar();

            String sql =
                "SELECT v.*, u.nombre AS nombreUsuario FROM venta v "
                + "LEFT JOIN usuario u ON v.idUsuario = u.idUsuario "
                + "ORDER BY v.idVenta DESC";

            PreparedStatement ps = cn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                BeanVenta v = new BeanVenta();
                v.setIdVenta(rs.getInt("idVenta"));
                v.setFechaVenta(rs.getString("fechaVenta"));
                v.setTotal(rs.getDouble("total"));
                v.setIgv(rs.getDouble("igv"));
                v.setMetodoPago(rs.getString("metodoPago"));
                v.setVuelto(rs.getDouble("vuelto"));
                v.setIdUsuario(rs.getInt("idUsuario"));
                v.setTipoComprobante(rs.getString("tipoComprobante"));
                v.setSerie(rs.getString("serie"));
                v.setNumero(rs.getInt("numero"));
                v.setClienteDocumento(rs.getString("clienteDocumento"));
                v.setClienteNombre(rs.getString("clienteNombre"));
                v.setClienteDireccion(rs.getString("clienteDireccion"));
                v.setHoraVenta(rs.getString("horaVenta"));
                v.setNombreUsuario(rs.getString("nombreUsuario"));
                lista.add(v);
            }

            rs.close();
            ps.close();
            cn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return lista;
    }

    public ArrayList<BeanVenta> listarVentasPaginado(int offset, int limite) {

        ArrayList<BeanVenta> lista = new ArrayList<>();

        try {

            Connection cn = con.conectar();

            String sql =
                "SELECT v.*, u.nombre AS nombreUsuario FROM venta v "
                + "LEFT JOIN usuario u ON v.idUsuario = u.idUsuario "
                + "ORDER BY v.idVenta DESC "
                + "LIMIT ? OFFSET ?";

            PreparedStatement ps = cn.prepareStatement(sql);
            ps.setInt(1, limite);
            ps.setInt(2, offset);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                BeanVenta v = new BeanVenta();
                v.setIdVenta(rs.getInt("idVenta"));
                v.setFechaVenta(rs.getString("fechaVenta"));
                v.setTotal(rs.getDouble("total"));
                v.setIgv(rs.getDouble("igv"));
                v.setMetodoPago(rs.getString("metodoPago"));
                v.setVuelto(rs.getDouble("vuelto"));
                v.setIdUsuario(rs.getInt("idUsuario"));
                v.setTipoComprobante(rs.getString("tipoComprobante"));
                v.setSerie(rs.getString("serie"));
                v.setNumero(rs.getInt("numero"));
                v.setClienteDocumento(rs.getString("clienteDocumento"));
                v.setClienteNombre(rs.getString("clienteNombre"));
                v.setClienteDireccion(rs.getString("clienteDireccion"));
                v.setHoraVenta(rs.getString("horaVenta"));
                v.setNombreUsuario(rs.getString("nombreUsuario"));
                lista.add(v);
            }

            rs.close();
            ps.close();
            cn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return lista;
    }

    public int contarVentas() {

        int total = 0;

        try {

            Connection cn = con.conectar();
            String sql = "SELECT COUNT(*) FROM venta";
            PreparedStatement ps = cn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                total = rs.getInt(1);
            }

            rs.close();
            ps.close();
            cn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return total;
    }
}