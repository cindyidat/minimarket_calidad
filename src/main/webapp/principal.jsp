<%@ page language="java"
contentType="text/html; charset=ISO-8859-1"
pageEncoding="ISO-8859-1"%>

<%@page import="bean.BeanUsuario"%>
<%@page import="bean.BeanVenta"%>
<%@page import="mysql.Sql_Dashboard"%>
<%@page import="mysql.Sql_Venta"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Locale"%>
<%@page import="util.Html"%>

<%!
// Genera una tarjeta KPI del panel (solo presentacion, sin logica de negocio).
private String tarjetaKpi(String icono, String claseIcono, String colorTexto,
                          String titulo, String valor, String detalle, String link) {

    StringBuilder sb = new StringBuilder();

    sb.append("<div class=\"col-12 col-sm-6 col-xl-3\">")
      .append("<div class=\"card card-dashboard h-100\"><div class=\"card-body\">")
      .append("<div class=\"d-flex align-items-center gap-3 mb-2\">")
      .append("<div class=\"icon-circle ").append(claseIcono).append("\">")
      .append("<i class=\"bi ").append(icono).append("\"></i></div>")
      .append("<div><h2 class=\"h6 mb-0 fw-bold\" style=\"color:var(--azul);\">").append(titulo).append("</h2>")
      .append("<div class=\"numero ").append(colorTexto).append("\">")
      .append(valor).append("</div></div></div>")
      .append("<div class=\"small text-muted mb-2\">").append(detalle).append("</div>");

    if (link != null) {
        sb.append("<a href=\"").append(link)
          .append("\" class=\"small fw-semibold text-decoration-none\" style=\"color:var(--azul);\">")
          .append("Ver detalle &rarr;</a>");
    }

    sb.append("</div></div></div>");
    return sb.toString();
}
%>

<%
BeanUsuario usuarioSesion =
(BeanUsuario)session.getAttribute("usuario");

if(usuarioSesion==null){
    response.sendRedirect("login.jsp");
    return;
}
int rolActual      = usuarioSesion.getIdRol();
boolean esAdmin      = (rolActual == 1);
boolean esAdminOJefe = (rolActual == 1 || rolActual == 2);

String nombreUsuario = usuarioSesion.getNombre() == null ? "" : usuarioSesion.getNombre();

Sql_Dashboard dashboardPrincipal = new Sql_Dashboard();

int totalProductos     = dashboardPrincipal.totalProductos();
int totalProveedores   = dashboardPrincipal.totalProveedores();
int totalUsuarios      = dashboardPrincipal.totalUsuarios();
int totalVentas        = dashboardPrincipal.totalVentas();
double montoVendido    = dashboardPrincipal.montoVendido();
int stockBajoPrincipal = dashboardPrincipal.stockBajo();
int porVencerPrincipal = dashboardPrincipal.productosPorVencer();
int vencidosPrincipal  = dashboardPrincipal.productosVencidos();

int ventasHoy          = dashboardPrincipal.ventasHoy();
double montoHoy        = dashboardPrincipal.montoVentasHoy();
int[] estadoInv        = dashboardPrincipal.estadoInventario();

int anioActual = java.time.LocalDate.now().getYear();
double[] ventasMes = dashboardPrincipal.ventasPorMes(anioActual);
StringBuilder ventasMesJs = new StringBuilder();
for (int i = 0; i < ventasMes.length; i++) {
    if (i > 0) ventasMesJs.append(",");
    ventasMesJs.append(String.format(Locale.US, "%.2f", ventasMes[i]));
}

ArrayList<BeanVenta> ventasRecientes = new Sql_Venta().listarVentasPaginado(0, 5);

String fechaHoy = java.time.LocalDate.now()
        .format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy"));

// Columnas: el grafico solo lo ven Administrador y Jefe de Inventario.
String claseGrafico = esAdminOJefe ? "col-lg-8" : "d-none";
String claseDona    = esAdminOJefe ? "col-lg-4" : "col-12";

request.setAttribute("paginaActiva", "inicio");
request.setAttribute("tituloPagina", "Panel Administrativo");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta charset="ISO-8859-1">
    <title>Panel Principal</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <link href="css/estilo.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <% if (esAdminOJefe) { %>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
    <% } %>
</head>

<body>

<div class="container-fluid">

    <div class="row">

        <%@ include file="header.jsp" %>

            <!-- ENCABEZADO -->
            <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-4">
                <div>
                    <h2 class="fw-bold mb-1" style="color:var(--azul);">
                        &iexcl;Bienvenido, <%=Html.escape(nombreUsuario)%>!
                    </h2>
                    <p class="text-muted mb-0">
                        Resumen del minimarket &middot; <%=fechaHoy%>
                    </p>
                </div>
            </div>

            <!-- INDICADORES -->
            <div class="row g-3 mb-4">

                <% if (esAdminOJefe) { %>
                <%=tarjetaKpi("bi-cart-check-fill", "icon-success", "text-success",
                        "Ventas de hoy", String.valueOf(ventasHoy),
                        "Total del dia: S/ " + String.format(Locale.US, "%.2f", montoHoy),
                        "reporteVentas.jsp")%>
                <% } %>

                <%=tarjetaKpi("bi-box-seam-fill", "icon-primary", "text-primary",
                        "Productos", String.valueOf(totalProductos),
                        "Productos registrados", "bandejaProducto.jsp")%>

                <%=tarjetaKpi("bi-exclamation-triangle-fill", "icon-danger", "text-danger",
                        "Stock bajo", String.valueOf(stockBajoPrincipal),
                        "Productos con stock bajo o agotado", "productosStockBajo.jsp")%>

                <%=tarjetaKpi("bi-clock-history", "icon-warning", "text-warning",
                        "Lotes por vencer", String.valueOf(porVencerPrincipal),
                        "Vencen en los proximos 7 dias", "bandejaVencimientos.jsp")%>

                <% if (esAdminOJefe) { %>
                <%=tarjetaKpi("bi-truck", "icon-primary", "text-primary",
                        "Proveedores", String.valueOf(totalProveedores),
                        "Proveedores registrados", "bandejaProveedor.jsp")%>
                <%=tarjetaKpi("bi-cash-coin", "icon-success", "text-success",
                        "Monto vendido", "S/ " + String.format(Locale.US, "%.2f", montoVendido),
                        "Ventas acumuladas (" + totalVentas + " comprobantes)", "reporteVentas.jsp")%>
                <% } %>

                <% if (esAdmin) { %>
                <%=tarjetaKpi("bi-people-fill", "icon-dark", "text-dark",
                        "Usuarios", String.valueOf(totalUsuarios),
                        "Cuentas del sistema", "bandejaUsuario.jsp")%>
                <% } %>

            </div>

            <!-- GRAFICOS -->
            <div class="row g-3 mb-4">

                <div class="<%=claseGrafico%>">
                    <div class="card card-dashboard h-100">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h3 class="h5 mb-0" style="color:var(--azul);">Ventas por mes</h3>
                                <span class="small text-muted">A&ntilde;o <%=anioActual%></span>
                            </div>
                            <div style="position:relative; height:280px;">
                                <canvas id="graficoVentasMes"></canvas>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="<%=claseDona%>">
                    <div class="card card-dashboard h-100">
                        <div class="card-body">
                            <h3 class="h5 mb-3" style="color:var(--azul);">Estado del inventario</h3>
                            <div style="position:relative; height:200px;" class="mb-3">
                                <canvas id="graficoInventario"></canvas>
                            </div>
                            <ul class="list-unstyled small mb-0">
                                <li class="d-flex justify-content-between mb-1">
                                    <span><span class="d-inline-block rounded-circle me-2"
                                        style="width:10px;height:10px;background:#003DA5;"></span>Disponibles</span>
                                    <strong><%=estadoInv[0]%></strong>
                                </li>
                                <li class="d-flex justify-content-between mb-1">
                                    <span><span class="d-inline-block rounded-circle me-2"
                                        style="width:10px;height:10px;background:#FFD200;"></span>Stock bajo</span>
                                    <strong><%=estadoInv[1]%></strong>
                                </li>
                                <li class="d-flex justify-content-between">
                                    <span><span class="d-inline-block rounded-circle me-2"
                                        style="width:10px;height:10px;background:#DC3545;"></span>Sin stock</span>
                                    <strong><%=estadoInv[2]%></strong>
                                </li>
                            </ul>
                        </div>
                    </div>
                </div>

            </div>

            <!-- ACTIVIDAD Y ALERTAS -->
            <div class="row g-3 mb-4">

                <div class="col-lg-7">
                    <div class="card card-dashboard h-100">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h3 class="h5 mb-0" style="color:var(--azul);">Actividad reciente</h3>
                                <% if (esAdminOJefe) { %>
                                <a href="reporteVentas.jsp" class="small fw-semibold text-decoration-none"
                                   style="color:var(--azul);">Ver todas &rarr;</a>
                                <% } %>
                            </div>

                            <% if (ventasRecientes.isEmpty()) { %>
                                <p class="text-muted mb-0">A&uacute;n no hay ventas registradas.</p>
                            <% } else { %>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead>
                                        <tr>
                                            <th>Comprobante</th>
                                            <th>Hora</th>
                                            <th>Pago</th>
                                            <th class="text-end">Total</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                    <% for (BeanVenta v : ventasRecientes) { %>
                                        <tr>
                                            <td><%=Html.escape(v.getNumeroComprobante())%></td>
                                            <td><%=Html.escape(v.getHoraVenta())%></td>
                                            <td><%=Html.escape(v.getMetodoPago())%></td>
                                            <td class="text-end fw-semibold">S/ <%=String.format(Locale.US, "%.2f", v.getTotal())%></td>
                                        </tr>
                                    <% } %>
                                    </tbody>
                                </table>
                            </div>
                            <% } %>
                        </div>
                    </div>
                </div>

                <div class="col-lg-5">
                    <div class="card card-dashboard h-100">
                        <div class="card-body">
                            <h3 class="h5 mb-3" style="color:var(--azul);">Accesos y alertas</h3>

                            <div class="list-group list-group-flush">

                                <a href="productosStockBajo.jsp"
                                   class="list-group-item list-group-item-action d-flex justify-content-between align-items-center px-0">
                                    Productos con stock bajo
                                    <span class="badge rounded-pill text-bg-danger"><%=stockBajoPrincipal%></span>
                                </a>

                                <a href="bandejaVencimientos.jsp"
                                   class="list-group-item list-group-item-action d-flex justify-content-between align-items-center px-0">
                                    Lotes por vencer
                                    <span class="badge rounded-pill text-bg-warning"><%=porVencerPrincipal%></span>
                                </a>

                                <a href="bandejaVencimientos.jsp"
                                   class="list-group-item list-group-item-action d-flex justify-content-between align-items-center px-0">
                                    Lotes vencidos
                                    <span class="badge rounded-pill text-bg-dark"><%=vencidosPrincipal%></span>
                                </a>

                                <a href="bandejaLote.jsp"
                                   class="list-group-item list-group-item-action d-flex justify-content-between align-items-center px-0">
                                    Control FEFO (lotes)
                                    <i class="bi bi-chevron-right small text-muted"></i>
                                </a>

                                <a href="bandejaMerma.jsp"
                                   class="list-group-item list-group-item-action d-flex justify-content-between align-items-center px-0">
                                    Control de mermas
                                    <i class="bi bi-chevron-right small text-muted"></i>
                                </a>

                            </div>
                        </div>
                    </div>
                </div>

            </div>

        </div><!-- cierra col-md-10 abierto por header.jsp -->

    </div>

</div>

<% if (esAdminOJefe) { %>
<script>
(function () {
    if (!window.Chart) return;

    const ventasMes = [<%=ventasMesJs%>];

    new Chart(document.getElementById('graficoVentasMes'), {
        type: 'bar',
        data: {
            labels: ['Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'],
            datasets: [{
                label: 'Ventas (S/)',
                data: ventasMes,
                backgroundColor: '#003DA5',
                borderRadius: 8,
                maxBarThickness: 36
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: { legend: { display: false } },
            scales: { y: { beginAtZero: true, ticks: { callback: v => 'S/ ' + v } } }
        }
    });
})();
</script>
<% } %>

<script>
(function () {
    if (!window.Chart) return;

    new Chart(document.getElementById('graficoInventario'), {
        type: 'doughnut',
        data: {
            labels: ['Disponibles', 'Stock bajo', 'Sin stock'],
            datasets: [{
                data: [<%=estadoInv[0]%>, <%=estadoInv[1]%>, <%=estadoInv[2]%>],
                backgroundColor: ['#003DA5', '#FFD200', '#DC3545'],
                borderWidth: 0
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            cutout: '68%',
            plugins: { legend: { display: false } }
        }
    });
})();
</script>

<%
String tipoAcceso = (String) session.getAttribute("tipoAcceso");
String mensajeAcceso = (String) session.getAttribute("mensajeAcceso");

if (mensajeAcceso != null) {
    String mensajeAccesoJs = mensajeAcceso
            .replace("\\", "\\\\")
            .replace("\"", "\\\"")
            .replace("\n", " ");
%>

<script>
Swal.fire({
    icon: "<%=tipoAcceso%>",
    title: "Control de Acceso",
    text: "<%=mensajeAccesoJs%>",
    confirmButtonText: "Aceptar"
});
</script>

<%
session.removeAttribute("tipoAcceso");
session.removeAttribute("mensajeAcceso");
}
%>

</body>
</html>
