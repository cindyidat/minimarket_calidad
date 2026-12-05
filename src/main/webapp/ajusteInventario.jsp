<%@ page language="java" contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="bean.BeanAjusteInventario" %>
<%@ page import="mysql.Sql_AjusteInventario" %>
<%@ page import="util.Html" %>

<%
request.setAttribute("paginaActiva", "ajuste");
request.setAttribute("tituloPagina", "Panel Administrativo");

Sql_AjusteInventario sqlAjuste = new Sql_AjusteInventario();
ArrayList<BeanAjusteInventario> historial = sqlAjuste.listarAjustes();
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
<meta charset="ISO-8859-1">
<title>Ajuste de Inventario</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<script src="js/validarPinSupervisor.js"></script>
<link href="css/estilo.css" rel="stylesheet">
</head>

<body>
<div class="container-fluid">
    <div class="row">

        <%@ include file="header.jsp" %>

            <div class="card card-resumen" style="border-top: 4px solid #fd7e14;">
                <div class="card-body">

                    <h2 class="mb-3" style="color:#B45309;">
                        <i class="bi bi-clipboard2-check-fill me-2"></i>
                        Ajuste Manual de Inventario
                    </h2>

                    <div class="alert alert-warning d-flex align-items-start" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2 mt-1"></i>
                        <div>
                            Usa este modulo cuando el conteo fisico no coincida con
                            el sistema (robo no registrado, error al recibir mercaderia,
                            producto danado sin reportar).<br>
                            <strong>Requiere PIN del Jefe de Inventario o Administrador.</strong>
                            Cada ajuste queda guardado en el historial con el motivo
                            y el supervisor que autorizo.
                        </div>
                    </div>

                    <hr>

                    <!-- FORMULARIO -->
                    <h3 class="h5 mb-3">
                        <i class="bi bi-pencil-square me-1"></i>
                        Registrar ajuste
                    </h3>

                    <div class="row g-3 mb-4">

                        <div class="col-md-3 position-relative">
                            <label class="form-label" for="buscarProducto">Producto</label>
                            <input type="text"
                                   id="buscarProducto"
                                   class="form-control"
                                   placeholder="Escribe el nombre del producto..."
                                   autocomplete="off">
                            <input type="hidden" id="cmbProducto">
                            <div id="sugerenciasProducto"
                                 class="list-group"
                                 style="position:absolute; z-index:1000; width:100%;">
                            </div>
                        </div>

                        <div class="col-md-3">
                            <label class="form-label" for="cmbLote">Lote</label>
                            <select id="cmbLote" class="form-select" disabled onchange="seleccionarLote()">
                                <option value="">Selecciona un producto primero...</option>
                            </select>
                        </div>

                        <div class="col-md-2">
                            <label class="form-label" for="stockSistemaVista">Stock en sistema (lote)</label>
                            <input type="number" id="stockSistemaVista"
                                   class="form-control bg-light" readonly
                                   placeholder="--">
                        </div>

                        <div class="col-md-2">
                            <label class="form-label" for="stockFisicoInput">Conteo fisico</label>
                            <input type="number" id="stockFisicoInput"
                                   class="form-control" min="0"
                                   placeholder="Unidades contadas"
                                   oninput="calcularDiferencia()">
                        </div>

                        <div class="col-md-2">
                            <label class="form-label" for="diferenciaVista">Diferencia</label>
                            <input type="text" id="diferenciaVista"
                                   class="form-control bg-light fw-bold" readonly
                                   placeholder="--">
                        </div>

                        <div class="col-md-6">
                            <label class="form-label" for="cmbMotivo">Motivo del ajuste</label>
                            <select id="cmbMotivo" class="form-select">
                                <option value="Robo o hurto">Robo / Hurto</option>
                                <option value="Error en recepcion de mercaderia">Error en recepcion de mercaderia</option>
                                <option value="Producto danado no registrado">Producto danado no registrado</option>
                                <option value="Error de conteo anterior">Error de conteo anterior</option>
                                <option value="Otro">Otro</option>
                            </select>
                        </div>

                    </div>

                    <!-- Boton: valida el formulario, pide PIN y envia -->
                    <button type="button" class="btn btn-warning fw-semibold"
                            onclick="solicitarPinYEnviar()">
                        <i class="bi bi-shield-lock-fill me-1"></i>
                        Solicitar PIN y registrar ajuste
                    </button>

                    <a href="reporteInventario.jsp" class="btn btn-secondary ms-2">
                        Volver
                    </a>

                    <!-- Formulario oculto: se envia solo tras PIN valido -->
                    <form id="formAjuste" action="ServletAjusteInventario"
                          method="post" style="display:none;">
                        <input type="hidden" name="idLote"      id="hiddenIdLote">
                        <input type="hidden" name="stockFisico" id="hiddenStockFisico">
                        <input type="hidden" name="motivo"      id="hiddenMotivo">
                    </form>

                    <hr class="my-4">

                    <!-- HISTORIAL -->
                    <h3 class="h5 mb-3">
                        <i class="bi bi-clock-history me-1"></i>
                        Historial de ajustes
                    </h3>

                    <% if (historial.isEmpty()) { %>
                    <p class="text-muted">Aun no se han registrado ajustes de inventario.</p>
                    <% } else { %>
                    <div class="table-responsive" tabindex="0">
                        <table class="table table-bordered table-hover align-middle table-sm">
                            <thead class="table-dark">
                                <tr>
                                    <th>#</th>
                                    <th>Producto</th>
                                    <th>Lote</th>
                                    <th class="text-center">Stock sistema</th>
                                    <th class="text-center">Conteo fisico</th>
                                    <th class="text-center">Diferencia</th>
                                    <th>Motivo</th>
                                    <th>Autorizo (PIN)</th>
                                    <th>Registro</th>
                                    <th>Fecha</th>
                                </tr>
                            </thead>
                            <tbody>
                            <%
                            for (BeanAjusteInventario a : historial) {
                                int dif = a.getDiferencia();
                                String cls = dif < 0 ? "text-danger fw-bold"
                                           : dif > 0 ? "text-success fw-bold"
                                           : "text-muted";
                                String signo = dif > 0 ? "+" : "";
                            %>
                                <tr>
                                    <td><%= a.getIdAjuste() %></td>
                                    <td><%= Html.escape(a.getNombreProducto()) %></td>
                                    <td>#<%= a.getIdLote() %> <small class="text-muted">(vence <%= a.getFechaVencimientoLote() %>)</small></td>
                                    <td class="text-center"><%= a.getStockSistema() %></td>
                                    <td class="text-center"><%= a.getStockFisico() %></td>
                                    <td class="text-center <%= cls %>">
                                        <%= signo %><%= dif %>
                                    </td>
                                    <td><%= Html.escape(a.getMotivo()) %></td>
                                    <td><%= Html.escape(a.getSupervisorAut()) %></td>
                                    <td><%= Html.escape(a.getUsuarioRegistra()) %></td>
                                    <td><%= Html.escape(a.getFechaAjuste()) %></td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } %>

                </div><!-- /card-body -->
            </div><!-- /card -->
        </div><!-- cierra col-md-10 de header.jsp -->
    </div>

<script src="js/autocompleteProducto.js"></script>
<script>
initAutocompleteProducto({
    inputId: "buscarProducto",
    hiddenId: "cmbProducto",
    sugerenciasId: "sugerenciasProducto",
    onSeleccionar: function (producto) {
        // Al elegir un producto, se cargan SUS LOTES por AJAX.
        // El ajuste se hace siempre sobre un lote puntual, no sobre el stock total.
        cargarLotesDelProducto(producto.id);
        document.getElementById("stockFisicoInput").value  = "";
        document.getElementById("diferenciaVista").value   = "--";
        document.getElementById("diferenciaVista").className = "form-control bg-light fw-bold";
    }
});

function cargarLotesDelProducto(idProducto) {
    var combo = document.getElementById("cmbLote");
    combo.disabled = true;
    combo.innerHTML = "<option value=''>Cargando lotes...</option>";
    document.getElementById("stockSistemaVista").value = "";

    fetch("ServletLotesPorProducto?idProducto=" + idProducto)
        .then(function(resp) { return resp.json(); })
        .then(function(lotes) {
            if (lotes.length === 0) {
                combo.innerHTML = "<option value=''>Este producto no tiene lotes registrados</option>";
                return;
            }
            var html = "<option value=''>Selecciona un lote...</option>";
            lotes.forEach(function(l) {
                html += "<option value='" + l.idLote + "' data-cantidad='" + l.cantidad + "'>" +
                        "Lote #" + l.idLote + " - Stock: " + l.cantidad +
                        " - Vence: " + l.fechaVencimiento + "</option>";
            });
            combo.innerHTML = html;
            combo.disabled = false;
        })
        .catch(function() {
            combo.innerHTML = "<option value=''>Error al cargar lotes</option>";
        });
}

function seleccionarLote() {
    var combo = document.getElementById("cmbLote");
    var opcion = combo.options[combo.selectedIndex];
    var cantidad = opcion.getAttribute("data-cantidad");

    document.getElementById("stockSistemaVista").value = cantidad ? cantidad : "";
    document.getElementById("stockFisicoInput").value  = "";
    document.getElementById("diferenciaVista").value   = "--";
    document.getElementById("diferenciaVista").className = "form-control bg-light fw-bold";
}

function calcularDiferencia() {
    var sistema = parseInt(document.getElementById("stockSistemaVista").value);
    var fisico  = parseInt(document.getElementById("stockFisicoInput").value);
    var campo   = document.getElementById("diferenciaVista");
    if (isNaN(sistema) || isNaN(fisico)) {
        campo.value = "--";
        campo.className = "form-control bg-light fw-bold";
        return;
    }
    var dif = fisico - sistema;
    campo.value = (dif > 0 ? "+" : "") + dif;
    campo.className = "form-control bg-light fw-bold " +
        (dif < 0 ? "text-danger" : dif > 0 ? "text-success" : "text-muted");
}

function solicitarPinYEnviar() {
    var idLote      = document.getElementById("cmbLote").value;
    var stockFisico = document.getElementById("stockFisicoInput").value;
    var motivo      = document.getElementById("cmbMotivo").value;

    if (!idLote) {
        Swal.fire("Atencion", "Selecciona un lote.", "warning");
        return;
    }
    if (stockFisico === "" || parseInt(stockFisico) < 0) {
        Swal.fire("Atencion", "Ingresa el conteo fisico (minimo 0).", "warning");
        return;
    }

    // Reutiliza exactamente la misma funcion del proyecto (validarPinSupervisor.js)
    solicitarPinSupervisor(function(nombreSupervisor) {
        document.getElementById("hiddenIdLote").value      = idLote;
        document.getElementById("hiddenStockFisico").value = stockFisico;
        document.getElementById("hiddenMotivo").value      = motivo;
        document.getElementById("formAjuste").submit();
    });
}
</script>

<%
String tipo = (String) session.getAttribute("tipo");
String mensaje = (String) session.getAttribute("mensaje");
if (mensaje != null) {
    String mensajeJs = mensaje.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ");
%>
<script>
Swal.fire({
    icon: "<%=tipo%>",
    title: "Sistema",
    text: "<%=mensajeJs%>",
    confirmButtonText: "Aceptar"
});
</script>
<%
session.removeAttribute("tipo");
session.removeAttribute("mensaje");
}
%>

</body>
</html>
