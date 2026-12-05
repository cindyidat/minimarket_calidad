<%@ page language="java"
contentType="text/html; charset=ISO-8859-1"
pageEncoding="ISO-8859-1"%>

<%@page import="bean.BeanUsuario"%>
<%@page import="mysql.Sql_Dashboard"%>

<%
BeanUsuario usuario =
(BeanUsuario)session.getAttribute("usuario");

if(usuario==null){
    response.sendRedirect("login.jsp");
    return;
}

Sql_Dashboard dashboard =
new Sql_Dashboard();

int stockBajo =
dashboard.stockBajo();

int porVencer =
dashboard.productosPorVencer();

int vencidos =
dashboard.productosVencidos();

int totalNotificaciones =
dashboard.totalNotificaciones();

String paginaActiva =
(request.getAttribute("paginaActiva") != null)
? (String) request.getAttribute("paginaActiva") : "";

String tituloPagina =
(request.getAttribute("tituloPagina") != null)
? (String) request.getAttribute("tituloPagina") : "Panel Administrativo";

String subtituloPagina =
(request.getAttribute("subtituloPagina") != null)
? (String) request.getAttribute("subtituloPagina") : "Tienda Mass - Sistema de Gestion FEFO";
%>

<%
request.setAttribute("badgeStockBajo", stockBajo);
request.setAttribute("badgePorVencer", porVencer);
%>
<link rel="icon" href="favicon.ico">
<link rel="stylesheet" href="css/tema.css?v=2">
<script src="js/tema.js?v=2"></script>
<%-- Menu lateral: se arma segun el rol (ver menu.jsp) --%>
<jsp:include page="menu.jsp" />

<div class="col-md-10 p-4 contenido-principal" role="main">

    <div class="d-flex justify-content-between align-items-center header-bienvenida">

        <div>
            <h1>
                <%= tituloPagina %>
            </h1>
            <div class="subtitulo">
                <%= subtituloPagina %>
            </div>
        </div>

        <div class="d-flex align-items-center gap-2 flex-wrap justify-content-end">

        <div class="dropdown">

            <button class="btn btn-notif" type="button"
                    data-bs-toggle="dropdown" data-bs-auto-close="outside"
                    aria-expanded="false"
                    aria-label="Apariencia: modo d&iacute;a, modo noche y luz nocturna">

                <i class="bi bi-sun-fill" data-tema-icono></i>
                <span class="d-none d-sm-inline">Apariencia</span>

            </button>

            <ul class="dropdown-menu dropdown-menu-end" style="min-width:min(260px,90vw);">

                <li>
                    <h6 class="dropdown-header">Apariencia</h6>
                </li>

                <li>
                    <button type="button" class="dropdown-item" data-tema-set="claro" aria-pressed="true">
                        <i class="bi bi-sun-fill me-2"></i>
                        Modo d&iacute;a
                        <i class="bi bi-check-lg ms-2 tema-check"></i>
                    </button>
                </li>

                <li>
                    <button type="button" class="dropdown-item" data-tema-set="oscuro" aria-pressed="false">
                        <i class="bi bi-moon-stars-fill me-2"></i>
                        Modo noche
                        <i class="bi bi-check-lg ms-2 tema-check"></i>
                    </button>
                </li>

                <li><hr class="dropdown-divider"></li>

                <li>
                    <button type="button" class="dropdown-item" data-luz-toggle aria-pressed="false">
                        <i class="bi bi-sunset-fill me-2"></i>
                        Luz nocturna
                        <small class="ms-2" data-luz-estado>Desactivada</small>
                    </button>
                </li>

            </ul>

        </div>

        <div class="dropdown">

            <button class="btn btn-notif position-relative" data-bs-toggle="dropdown">

                <i class="bi bi-bell-fill"></i>
                Notificaciones

                <% if(totalNotificaciones > 0){ %>

                <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger">
                    <%=totalNotificaciones%>
                </span>

                <% } %>

            </button>

            <ul class="dropdown-menu dropdown-menu-end" style="min-width:min(350px,90vw);">

                <li>
                    <h6 class="dropdown-header">
                        Centro de Notificaciones
                    </h6>
                </li>

                <% if(stockBajo > 0){ %>

                <li>
                    <a class="dropdown-item text-danger" href="productosStockBajo.jsp">
                        <i class="bi bi-exclamation-circle-fill me-2"></i>
                        Existen
                        <strong><%=stockBajo%></strong>
                        productos con stock bajo
                    </a>
                </li>

                <% } %>

                <% if(porVencer > 0){ %>

                <li>
                    <a class="dropdown-item text-warning" href="bandejaVencimientos.jsp">
                        <i class="bi bi-clock-history me-2"></i>
                        Existen
                        <strong><%=porVencer%></strong>
                        lotes proximos a vencer
                    </a>
                </li>

                <% } %>

                <% if(vencidos > 0){ %>

                <li>
                    <a class="dropdown-item text-dark" href="bandejaMerma.jsp">
                        <i class="bi bi-x-circle-fill me-2"></i>
                        Existen
                        <strong><%=vencidos%></strong>
                        lotes vencidos
                    </a>
                </li>

                <% } %>

                <% if(totalNotificaciones == 0){ %>

                <li>
                    <span class="dropdown-item text-success">
                        No existen alertas pendientes
                    </span>
                </li>

                <% } %>

            </ul>

        </div>

        </div>

    </div>

    <hr>