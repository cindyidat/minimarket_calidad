package util;

/**
 * Utilidad para escapar texto antes de imprimirlo en una vista JSP.
 *
 * Cualquier texto que el usuario pudo haber escrito (nombre de producto,
 * proveedor, categoria, etc.) debe pasar por aqui antes de imprimirse
 * con <%= %>. Sin esto, alguien podria registrar un producto con nombre
 * "<script>...</script>" y ese codigo se ejecutaria en el navegador de
 * cualquiera que vea la bandeja (ataque XSS).
 *
 * Uso en el JSP:
 *   <%=Html.escape(p.getNombreProducto())%>
 *
 * NO es necesario usarlo en numeros, ids, fechas, ni en valores fijos
 * que el propio sistema genera (esos no pueden contener un script).
 */
public class Html {

    public static String escape(String texto) {

        if (texto == null) {
            return "";
        }

        return texto
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
} //