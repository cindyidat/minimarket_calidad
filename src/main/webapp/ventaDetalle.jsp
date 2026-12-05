<%@ page language="java" contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1"%>
<%@page import="java.util.ArrayList"%>
<%@page import="bean.BeanCarrito"%>
<%@page import="bean.BeanProducto"%>
<%@page import="mysql.Sql_Producto"%>
<%@ page import="util.Html" %>

<%
Sql_Producto sqlProducto = new Sql_Producto();
ArrayList<BeanProducto> productos = sqlProducto.listarProductosActivos();
ArrayList<BeanCarrito> carrito = (ArrayList<BeanCarrito>) session.getAttribute("carrito");

if(carrito == null){
    carrito = new ArrayList<BeanCarrito>();
}

// CALCULAR IGV POR TIPO DE PRODUCTO
double opGravada   = 0;
double opExonerada = 0;

for(BeanCarrito c : carrito){
    if("GRAVADO".equals(c.getTipoIgv())){
        opGravada   += c.getSubtotal();
    } else {
        opExonerada += c.getSubtotal();
    }
}

double igv   = Math.round(opGravada * 0.18 * 100.0) / 100.0;
double total = Math.round((opGravada + opExonerada + igv) * 100.0) / 100.0;

// Datos del comprobante devueltos por el servlet si la validación falló
String compTipo   = (String) session.getAttribute("compTipo");
String compDoc    = (String) session.getAttribute("compDoc");
String compNombre = (String) session.getAttribute("compNombre");
String compDir    = (String) session.getAttribute("compDir");
session.removeAttribute("compTipo");
session.removeAttribute("compDoc");
session.removeAttribute("compNombre");
session.removeAttribute("compDir");
if(compTipo == null){ compTipo = "BOLETA"; }
if(compDoc == null){ compDoc = ""; }
if(compNombre == null){ compNombre = ""; }
if(compDir == null){ compDir = ""; }

request.setAttribute("paginaActiva", "venta");
request.setAttribute("tituloPagina", "Panel Administrativo");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
<meta charset="ISO-8859-1">
<title>Registro de Venta</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<link href="css/estilo.css" rel="stylesheet">
<style>
    /* Secciones de la pantalla de venta */
    .venta-seccion{ border:none; border-radius:var(--radio); box-shadow:var(--sombra); }
    .venta-seccion-titulo{
        display:flex; align-items:center; gap:.55rem;
        font-weight:700; color:var(--azul); margin-bottom:1rem;
    }
    .venta-seccion-titulo i{
        width:30px; height:30px; border-radius:9px;
        display:inline-flex; align-items:center; justify-content:center;
        background:#FFF2CC; color:#8A6800; font-size:.95rem;
    }
    .venta-thead th{
        background:var(--azul); color:var(--blanco);
        font-size:.78rem; font-weight:600; letter-spacing:.04em;
        text-transform:uppercase; border:none; padding:.85rem .75rem;
    }
    .venta-vacio{ text-align:center; padding:2rem 1rem; color:var(--gris-texto); }
    .venta-vacio-icono{
        width:56px; height:56px; margin:0 auto .6rem; border-radius:50%;
        display:flex; align-items:center; justify-content:center;
        background:var(--gris-fondo); font-size:1.5rem;
    }
    .venta-resumen-fila{
        display:flex; justify-content:space-between; align-items:center;
        padding:.6rem 0; border-bottom:1px dashed var(--gris-borde);
    }
    .venta-total-caja{
        display:flex; justify-content:space-between; align-items:center;
        background:var(--azul-suave); border-left:5px solid var(--amarillo);
        border-radius:12px; padding:.9rem 1rem;
    }
    .venta-total{ font-size:1.6rem; font-weight:800; color:var(--azul); }
    .venta-vuelto{
        background:#FFF2CC; color:#8A6800; border-radius:12px;
        padding:.6rem 1rem; font-size:1.05rem;
    }
</style>
</head>

<body>

<div class="container-fluid">
    <div class="row">

        <%@ include file="header.jsp" %>

            <div class="card card-resumen">
                <div class="card-body">

                    <h4 class="mb-1">Registro de Venta</h4>
                    <p class="text-muted small mb-4">Agrega los productos, completa los datos del comprobante y confirma el cobro.</p>

                    <!-- 1. AGREGAR PRODUCTO -->
                    <div class="card venta-seccion mb-4">
                        <div class="card-body">
                            <div class="venta-seccion-titulo"><i class="bi bi-cart-plus"></i> Agregar producto</div>
                            <form action="ServletAgregarDetalle" method="post">
                                <div class="row g-3 align-items-end">
                                    <div class="col-md-7 position-relative">
                                        <label class="form-label small fw-semibold" for="buscarProducto">Producto</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="bi bi-search"></i></span>
                                            <input type="text"
                                                   id="buscarProducto"
                                                   class="form-control"
                                                   placeholder="Escribe el nombre del producto..."
                                                   autocomplete="off"
                                                   required>
                                        </div>
                                        <input type="hidden" id="idProductoSeleccionado" name="idProducto">
                                        <div id="sugerenciasProducto"
                                             class="list-group"
                                             style="position:absolute; z-index:1000; width:100%;">
                                        </div>
                                    </div>
                                    <div class="col-md-2">
                                        <label class="form-label small fw-semibold" for="txtCantidad">Cantidad</label>
                                        <input type="number"
                                               min="1"
                                               step="1"
                                               required
                                               value=""
                                               name="cantidad"
                                               id="txtCantidad"
                                               class="form-control">
                                    </div>
                                    <div class="col-md-3">
                                        <button type="submit" class="btn btn-primary w-100">
                                            <i class="bi bi-plus-lg"></i> Agregar
                                        </button>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </div>

                    <!-- 2. DETALLE DE LA VENTA -->
                    <div class="card venta-seccion mb-4">
                        <div class="card-body p-0">
                            <div class="table-responsive">
                                <table class="table align-middle mb-0">
                                    <thead class="venta-thead">
                                        <tr>
                                            <th class="ps-3">Producto</th>
                                            <th class="text-center">Cantidad</th>
                                            <th class="text-end">Precio unit.</th>
                                            <th class="text-end">Subtotal</th>
                                            <th class="text-center pe-3">Acci&oacute;n</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                    <% if(carrito.isEmpty()){ %>
                                        <tr>
                                            <td colspan="5">
                                                <div class="venta-vacio">
                                                    <div class="venta-vacio-icono"><i class="bi bi-cart"></i></div>
                                                    <div class="fw-semibold">No hay productos agregados</div>
                                                    <div class="small">Busca un producto y agr&eacute;galo para iniciar la venta.</div>
                                                </div>
                                            </td>
                                        </tr>
                                    <% } %>
                                    <% for(int i = 0; i < carrito.size(); i++){
                                           BeanCarrito c = carrito.get(i); %>
                                        <tr>
                                            <td class="ps-3"><%=Html.escape(c.getNombreProducto())%></td>
                                            <td class="text-center"><%=c.getCantidad()%></td>
                                            <td class="text-end">S/ <%=String.format("%.2f", c.getPrecio())%></td>
                                            <td class="text-end fw-semibold">S/ <%=String.format("%.2f", c.getSubtotal())%></td>
                                            <td class="text-center pe-3">
                                                <button type="button"
                                                        class="btn btn-sm btn-outline-primary me-1 btn-editar-linea"
                                                        title="Editar cantidad"
                                                        data-indice="<%=i%>"
                                                        data-nombre="<%=Html.escape(c.getNombreProducto())%>"
                                                        data-cantidad="<%=c.getCantidad()%>">
                                                    <i class="bi bi-pencil"></i>
                                                </button>
                                                <form action="ServletQuitarDetalle" method="post" class="m-0 d-inline-block">
                                                    <input type="hidden" name="indice" value="<%=i%>">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="Quitar producto">
                                                        <i class="bi bi-trash"></i>
                                                    </button>
                                                </form>
                                            </td>
                                        </tr>
                                    <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- 3. COMPROBANTE, PAGO Y RESUMEN -->
                    <form action="ServletConfirmarVenta" method="post">
                    <div class="row g-4">

                        <div class="col-lg-7">
                            <div class="card venta-seccion h-100">
                                <div class="card-body">

                                    <div class="venta-seccion-titulo"><i class="bi bi-receipt"></i> Datos del comprobante</div>

                                    <div class="mb-3">
                                        <label for="tipoComprobante" class="form-label small fw-semibold">Tipo de comprobante</label>
                                        <select name="tipoComprobante" id="tipoComprobante"
                                                class="form-select"
                                                onchange="cambiarComprobante(this.value)">
                                            <option value="BOLETA" <%= "BOLETA".equals(compTipo) ? "selected" : "" %>>Boleta</option>
                                            <option value="FACTURA" <%= "FACTURA".equals(compTipo) ? "selected" : "" %>>Factura</option>
                                        </select>
                                    </div>

                                    <div class="row g-3 mb-3">
                                        <div class="col-md-4">
                                            <label for="clienteDocumento" id="lblDocumento" class="form-label small fw-semibold">DNI (opcional)</label>
                                            <input type="text"
                                                   name="clienteDocumento"
                                                   id="clienteDocumento"
                                                   class="form-control"
                                                   maxlength="8"
                                                   inputmode="numeric"
                                                   autocomplete="off"
                                                   placeholder="8 d&iacute;gitos"
                                                   value="<%=Html.escape(compDoc)%>"
                                                   oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                                        </div>
                                        <div class="col-md-8">
                                            <label for="clienteNombre" id="lblNombre" class="form-label small fw-semibold">Nombre (opcional)</label>
                                            <input type="text"
                                                   name="clienteNombre"
                                                   id="clienteNombre"
                                                   class="form-control"
                                                   maxlength="150"
                                                   autocomplete="off"
                                                   placeholder="Cliente varios"
                                                   value="<%=Html.escape(compNombre)%>">
                                        </div>
                                        <div class="col-12" id="divDireccion" style="display:none;">
                                            <label for="clienteDireccion" class="form-label small fw-semibold">Direcci&oacute;n</label>
                                            <input type="text"
                                                   name="clienteDireccion"
                                                   id="clienteDireccion"
                                                   class="form-control"
                                                   maxlength="200"
                                                   autocomplete="off"
                                                   placeholder="Direcci&oacute;n fiscal del cliente"
                                                   value="<%=Html.escape(compDir)%>">
                                        </div>
                                    </div>

                                    <div class="venta-seccion-titulo mt-4"><i class="bi bi-credit-card"></i> Pago</div>

                                    <div class="mb-3">
                                        <label for="metodoPago" class="form-label small fw-semibold">M&eacute;todo de pago</label>
                                        <select name="metodoPago" id="metodoPago"
                                                class="form-select"
                                                onchange="mostrarEfectivo(this.value)">
                                            <option value="EFECTIVO">Efectivo</option>
                                            <option value="YAPE">Yape</option>
                                            <option value="PLIN">Plin</option>
                                            <option value="TARJETA_DEBITO">Tarjeta D&eacute;bito</option>
                                            <option value="TARJETA_CREDITO">Tarjeta Cr&eacute;dito</option>
                                        </select>
                                    </div>

                                    <!-- Monto entregado y vuelto (solo efectivo) -->
                                    <div id="divEfectivo" class="row g-3 align-items-end mb-3">
                                        <div class="col-md-6">
                                            <label class="form-label small fw-semibold" for="montoEntrega">Monto entregado</label>
                                            <div class="input-group">
                                                <span class="input-group-text">S/</span>
                                                <input type="number"
                                                       name="montoEntrega"
                                                       id="montoEntrega"
                                                       class="form-control"
                                                       step="0.05"
                                                       min="0"
                                                       placeholder="0.00"
                                                       oninput="calcularVuelto(this.value)"
                                                       onblur="formatearEntrega(this)">
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="venta-vuelto">Vuelto: <strong>S/ <span id="vuelto">0.00</span></strong></div>
                                        </div>
                                    </div>

                                    <!-- Referencia del pago electronico (tarjeta o Yape/Plin) -->
                                    <div id="divReferencia" class="row g-3 mb-3" style="display:none">
                                        <div class="col-md-4" id="colUltimos4" style="display:none">
                                            <label class="form-label small fw-semibold" for="txtUltimos4">&Uacute;ltimos 4 d&iacute;gitos</label>
                                            <input type="text" name="txtUltimos4" id="txtUltimos4"
                                                   class="form-control" maxlength="4" inputmode="numeric"
                                                   placeholder="1234" autocomplete="off">
                                        </div>
                                        <div class="col-md-4" id="colAutorizacion" style="display:none">
                                            <label class="form-label small fw-semibold" for="txtAutorizacion">C&oacute;digo de autorizaci&oacute;n</label>
                                            <input type="text" name="txtAutorizacion" id="txtAutorizacion"
                                                   class="form-control" maxlength="6"
                                                   placeholder="Del voucher" autocomplete="off">
                                        </div>
                                        <div class="col-md-6" id="colOperacion" style="display:none">
                                            <label class="form-label small fw-semibold" for="txtOperacion">C&oacute;digo de operaci&oacute;n</label>
                                            <input type="text" name="txtOperacion" id="txtOperacion"
                                                   class="form-control" maxlength="20"
                                                   placeholder="C&oacute;digo de la app" autocomplete="off">
                                        </div>
                                    </div>

                                </div>
                            </div>
                        </div>

                        <div class="col-lg-5">
                            <div class="card venta-seccion h-100">
                                <div class="card-body d-flex flex-column">

                                    <div class="venta-seccion-titulo"><i class="bi bi-calculator"></i> Resumen de la venta</div>

                                    <div class="venta-resumen-fila">
                                        <span>OP. Exonerada</span>
                                        <strong>S/ <%=String.format("%.2f", opExonerada)%></strong>
                                    </div>
                                    <div class="venta-resumen-fila">
                                        <span>OP. Gravada</span>
                                        <strong>S/ <%=String.format("%.2f", opGravada)%></strong>
                                    </div>
                                    <div class="venta-resumen-fila">
                                        <span>IGV (18%)</span>
                                        <strong>S/ <%=String.format("%.2f", igv)%></strong>
                                    </div>

                                    <div class="venta-total-caja mt-3">
                                        <span class="fw-bold">TOTAL A PAGAR</span>
                                        <span class="venta-total">S/ <%=String.format("%.2f", total)%></span>
                                    </div>

                                    <% if(carrito.isEmpty()){ %>
                                    <div class="small text-muted mt-3">
                                        <i class="bi bi-info-circle"></i>
                                        Completa los campos y agrega productos para registrar la venta.
                                    </div>
                                    <% } %>

                                    <div class="mt-auto pt-4 d-flex gap-2">
                                        <button type="submit" class="btn btn-primary flex-fill">
                                            <i class="bi bi-check2-circle"></i> Confirmar Venta
                                        </button>
                                        <a href="principal.jsp" class="btn btn-outline-secondary">
                                            <i class="bi bi-arrow-left"></i> Volver
                                        </a>
                                    </div>

                                </div>
                            </div>
                        </div>

                    </div>
                    <input type="hidden" id="totalHidden" value="<%=total%>">
                    </form>

                </div>
            </div>

        </div>
    </div>

<form id="formEditarDetalle" action="ServletEditarDetalle" method="post" class="d-none">
    <input type="hidden" name="indice" id="editIndice">
    <input type="hidden" name="cantidad" id="editCantidad">
</form>

<script src="js/autocompleteProducto.js"></script>
<script>
    initAutocompleteProducto({
        inputId: "buscarProducto",
        hiddenId: "idProductoSeleccionado",
        sugerenciasId: "sugerenciasProducto"
    });

    document.querySelector("form[action='ServletAgregarDetalle']").addEventListener("submit", function (e) {
        var idProducto = document.getElementById("idProductoSeleccionado").value;
        if (idProducto === "") {
            e.preventDefault();
            alert("Por favor selecciona un producto de la lista de sugerencias.");
        }
    });

    window.addEventListener("load", function () {
        document.getElementById("buscarProducto").value = "";
        document.getElementById("idProductoSeleccionado").value = "";
        document.getElementById("txtCantidad").value = "";
    });

    function cambiarComprobante(tipo) {
        var esFactura = (tipo === "FACTURA");
        var doc = document.getElementById("clienteDocumento");

        document.getElementById("lblDocumento").innerHTML =
            esFactura ? "<strong>RUC:</strong>" : "<strong>DNI (opcional):</strong>";
        document.getElementById("lblNombre").innerHTML =
            esFactura ? "<strong>Razón social:</strong>" : "<strong>Nombre (opcional):</strong>";

        doc.maxLength = esFactura ? 11 : 8;
        doc.placeholder = esFactura ? "11 dígitos" : "8 dígitos";
        doc.value = doc.value.substring(0, doc.maxLength);
        document.getElementById("clienteNombre").placeholder =
            esFactura ? "Razón social del cliente" : "Cliente varios";
        document.getElementById("divDireccion").style.display =
            esFactura ? "block" : "none";
    }

    document.querySelector("form[action='ServletConfirmarVenta']").addEventListener("submit", function (e) {
        var tipo   = document.getElementById("tipoComprobante").value;
        var doc    = document.getElementById("clienteDocumento").value.trim();
        var nombre = document.getElementById("clienteNombre").value.trim();
        var dir    = document.getElementById("clienteDireccion").value.trim();
        var error  = "";

        if (tipo === "FACTURA") {
            if (!/^[0-9]{11}$/.test(doc))   error = "Para emitir una factura debe ingresar un RUC de 11 dígitos.";
            else if (nombre === "")         error = "Para emitir una factura debe ingresar la razón social del cliente.";
            else if (dir === "")            error = "Para emitir una factura debe ingresar la dirección del cliente.";
        } else if (doc !== "" || nombre !== "") {
            if (!/^[0-9]{8}$/.test(doc))    error = "El DNI debe tener 8 dígitos.";
            else if (nombre === "")         error = "Ingrese el nombre del cliente junto con su DNI, o deje ambos campos vacíos.";
        }

        // Referencia del pago electronico
        var metodo = document.getElementById("metodoPago").value;
        var ult4   = document.getElementById("txtUltimos4").value.trim();
        var aut    = document.getElementById("txtAutorizacion").value.trim();
        var oper   = document.getElementById("txtOperacion").value.trim();
        if (error === "" && metodo.indexOf("TARJETA") === 0) {
            if (!/^[0-9]{4}$/.test(ult4))         error = "Ingrese los últimos 4 dígitos de la tarjeta (del voucher).";
            else if (!/^[A-Za-z0-9]{6}$/.test(aut)) error = "Ingrese el código de autorización de 6 caracteres (del voucher).";
        } else if (error === "" && (metodo === "YAPE" || metodo === "PLIN")) {
            if (!/^[A-Za-z0-9]{3,20}$/.test(oper)) error = "Ingrese el código de operación de " + (metodo === "YAPE" ? "Yape" : "Plin") + ".";
        }

        // Boleta mayor al limite: el DNI es obligatorio
        var totalVenta = parseFloat(document.getElementById("totalHidden").value);
        if (error === "" && tipo !== "FACTURA" && totalVenta > 700 && doc === "") {
            error = "Para ventas mayores a S/ 700 debe identificar al cliente con su DNI.";
        }

        if (error !== "") {
            e.preventDefault();
            Swal.fire({ icon: "error", title: "Sistema de Ventas", text: error, confirmButtonText: "Aceptar" });
        }
    });

    // Solo se aceptan numeros en DNI/RUC: las letras ni se muestran
    document.getElementById("clienteDocumento").addEventListener("input", function () {
        this.value = this.value.replace(/\D/g, "");
    });

    cambiarComprobante(document.getElementById("tipoComprobante").value);

    function mostrarEfectivo(metodo) {
        document.getElementById("divEfectivo").style.display =
            metodo === "EFECTIVO" ? "flex" : "none";

        var esTarjeta = metodo.indexOf("TARJETA") === 0;
        var esApp     = (metodo === "YAPE" || metodo === "PLIN");

        document.getElementById("divReferencia").style.display =
            (esTarjeta || esApp) ? "flex" : "none";
        document.getElementById("colUltimos4").style.display =
            esTarjeta ? "block" : "none";
        document.getElementById("colAutorizacion").style.display =
            esTarjeta ? "block" : "none";
        document.getElementById("colOperacion").style.display =
            esApp ? "block" : "none";
    }

    // Al salir del campo, muestra el monto con sus 2 decimales (ej. 50 -> 50.00)
    function formatearEntrega(input) {
        let valor = parseFloat(input.value);
        if (!isNaN(valor)) {
            input.value = valor.toFixed(2);
            calcularVuelto(input.value);
        }
    }

        // Editar la cantidad de una linea del carrito (SweetAlert2)
    document.querySelectorAll(".btn-editar-linea").forEach(function (btn) {
        btn.addEventListener("click", function () {
            var indice   = this.getAttribute("data-indice");
            var nombre   = this.getAttribute("data-nombre");
            var cantidad = this.getAttribute("data-cantidad");

            Swal.fire({
                title: "Editar cantidad",
                text: nombre,
                input: "number",
                inputValue: cantidad,
                inputAttributes: { min: 1, step: 1 },
                showCancelButton: true,
                confirmButtonText: "Guardar",
                cancelButtonText: "Cancelar",
                inputValidator: function (valor) {
                    if (!valor || !/^[0-9]+$/.test(valor) || parseInt(valor, 10) < 1) {
                        return "Ingrese un numero entero mayor o igual a 1.";
                    }
                }
            }).then(function (r) {
                if (r.isConfirmed) {
                    document.getElementById("editIndice").value = indice;
                    document.getElementById("editCantidad").value = r.value;
                    document.getElementById("formEditarDetalle").submit();
                }
            });
        });
    });

    function calcularVuelto(monto) {
        let total   = parseFloat(document.getElementById("totalHidden").value);
        let entrega = parseFloat(monto) || 0;
        let vuelto  = entrega - total;
        document.getElementById("vuelto").textContent =
            vuelto >= 0 ? vuelto.toFixed(2) : "0.00";
    }
</script>

<%
String tipo = (String) session.getAttribute("tipo");
String mensaje = (String) session.getAttribute("mensaje");

if (mensaje != null) {
    String mensajeJs = mensaje
            .replace("\\", "\\\\")
            .replace("\"", "\\\"")
            .replace("\n", " ");
%>

<script>
Swal.fire({
    icon: "<%=tipo%>",
    title: "Sistema de Ventas",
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