package mysql;

import java.sql.Connection;
import java.sql.DriverManager;

public class Conexion {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(Conexion.class.getName());


    Connection cn;

    // Valores por defecto (los mismos de antes). Se pueden cambiar con las
    // variables de entorno DB_URL, DB_USER y DB_PASS sin tocar el código.
    private static final String URL_DEFECTO =
            "jdbc:mysql://localhost:3306/bd_minimarket"
            + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

    public Connection conectar() {

        try {

            Class.forName("com.mysql.cj.jdbc.Driver");

            String url = valor("DB_URL", URL_DEFECTO);
            String user = valor("DB_USER", "root");
            String pass = valor("DB_PASS", "");

            cn = DriverManager.getConnection(
                    url,
                    user,
                    pass);

        } catch (Exception e) {

            LOG.log(java.util.logging.Level.SEVERE, "Error en Conexion", e);
        }

        return cn;
    }

    private static String valor(String clave, String defecto) {
        String v = System.getenv(clave);
        return (v == null) ? defecto : v;
    }
}
