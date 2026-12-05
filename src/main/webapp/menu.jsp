<%@ page language="java" contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1"%>
<%@ page import="bean.BeanUsuario" %>
<%@ page import="seguridad.ControlAcceso" %>
<%@ page import="util.Html" %>
<%
/*
 * MENU LATERAL POR ROL
 * --------------------------------------------------------------
 * Un solo menu para todos los roles. Cada opcion se muestra solo si
 * ControlAcceso.tieneAcceso(...) lo permite, asi el menu y la seguridad
 * del filtro nunca se desincronizan: si cambias un permiso en
 * ControlAcceso.java, el menu se actualiza solo.
 * Las secciones sin ninguna opcion visible se ocultan completas.
 *
 * Columnas: { seccion, archivo, clave paginaActiva, icono, texto, badge }
 */
BeanUsuario menuUsuario = (BeanUsuario) session.getAttribute("usuario");
if (menuUsuario == null) { return; }

String menuActiva = (request.getAttribute("paginaActiva") != null)
        ? (String) request.getAttribute("paginaActiva") : "";

int menuIdRol = menuUsuario.getIdRol();

Integer badgeStock = (Integer) request.getAttribute("badgeStockBajo");
Integer badgeVencer = (Integer) request.getAttribute("badgePorVencer");

String[][] opciones = {
    {"General",        "principal.jsp",            "inicio",        "bi-house-door",        "Inicio",               ""},

    {"Cat&aacute;logo",       "bandejaProducto.jsp",      "productos",     "bi-box-seam",          "Productos",            ""},
    {"Cat&aacute;logo",       "bandejaProveedor.jsp",     "proveedores",   "bi-truck",             "Proveedores",          ""},

    {"Inventario",     "reporteInventario.jsp",    "inventario",    "bi-clipboard-data",    "Inventario",           ""},
    {"Inventario",     "ajusteInventario.jsp",     "ajuste",        "bi-pencil-square",     "Ajuste de inventario", ""},
    {"Inventario",     "productosStockBajo.jsp",   "stockBajo",     "bi-exclamation-circle","Stock bajo",           "stock"},
    {"Inventario",     "bandejaLote.jsp",          "lotes",         "bi-archive",           "Gesti&oacute;n de lotes",     ""},
    {"Inventario",     "bandejaVencimientos.jsp",  "vencimientos",  "bi-exclamation-triangle","Productos por vencer","vencer"},
    {"Inventario",     "bandejaMerma.jsp",         "mermas",        "bi-trash3",            "Gesti&oacute;n de mermas",    ""},

    {"Ventas",         "ventaDetalle.jsp",         "venta",         "bi-cart-check",        "Registrar venta",      ""},
    {"Ventas",         "reporteVentas.jsp",        "reporteVentas", "bi-graph-up-arrow",    "Reporte de ventas",    ""},

    {"Administraci&oacute;n", "bandejaUsuario.jsp",       "usuarios",      "bi-people",            "Trabajadores",         ""},
    {"Administraci&oacute;n", "bandejaAuditoria.jsp",     "auditoria",     "bi-shield-check",      "Auditor&iacute;a",            ""}
};
%>
<div class="col-md-2 sidebar" role="complementary" aria-label="Menu lateral">

    <div class="d-flex align-items-center justify-content-between menu-cabecera">

        <div class="menu-marca">
            <span class="menu-logo"><i class="bi bi-shop"></i></span>
            <span class="menu-marca-texto">Minimarket</span>
        </div>

        <button class="btn btn-menu d-md-none" type="button"
                data-bs-toggle="collapse" data-bs-target="#menuLinks"
                aria-controls="menuLinks" aria-expanded="false"
                aria-label="Abrir o cerrar el men&uacute;">
            <i class="bi bi-list"></i>
        </button>
    </div>

    <div class="collapse d-md-block" id="menuLinks">

        <!-- Tarjeta del usuario conectado -->
        <div class="menu-usuario">
            <div class="menu-avatar"><i class="bi bi-person-fill"></i></div>
            <div class="menu-usuario-datos">
                <div class="menu-usuario-nombre"><%= Html.escape(menuUsuario.getNombre()) %></div>
                <div class="menu-usuario-rol">
                    <i class="bi bi-shield-check"></i>
                    <%= ControlAcceso.nombreRol(menuIdRol) %>
                </div>
            </div>
        </div>

        <nav aria-label="Men&uacute; principal">
<%
String seccionActual = null;
boolean seccionAbierta = false;

for (String[] op : opciones) {

    // 1) Solo se muestra lo que el rol puede abrir
    if (!ControlAcceso.tieneAcceso("/" + op[1], menuIdRol)) {
        continue;
    }

    // 2) Titulo de seccion cuando cambia
    if (!op[0].equals(seccionActual)) {
        seccionActual = op[0];
%>
            <div class="menu-seccion"><%= seccionActual %></div>
<%
    }

    boolean activa = menuActiva.equals(op[2]);

    int badge = 0;
    if ("stock".equals(op[5]) && badgeStock != null)   { badge = badgeStock; }
    if ("vencer".equals(op[5]) && badgeVencer != null) { badge = badgeVencer; }
%>
            <a href="<%= op[1] %>" class="menu-item<%= activa ? " active" : "" %>"<%= activa ? " aria-current=\"page\"" : "" %>>
                <i class="bi <%= op[3] %>"></i>
                <span class="menu-texto"><%= op[4] %></span>
<% if (badge > 0) { %>
                <span class="menu-badge"><%= badge %></span>
<% } %>
            </a>
<%
}
%>
        </nav>

        <div class="menu-pie">
            <a href="ServletCerrarSesion" class="menu-item menu-salir">
                <i class="bi bi-box-arrow-left"></i>
                <span class="menu-texto">Cerrar sesi&oacute;n</span>
            </a>
        </div>

    </div>

</div>
