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
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
<meta charset="ISO-8859-1">
<title>Registro de Venta</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<link href="css/estilo.css" rel="stylesheet">
</head>

<body>

<div class="container-fluid">
    <div class="row">

        <%@ include file="header.jsp" %>

            <div class="card card-resumen">
                <div class="card-body">

                    <h4 class="mb-3">Registro de Venta</h4>
                    <hr>

                    <!-- FORMULARIO AGREGAR PRODUCTO -->
                    <form action="ServletAgregarDetalle" method="post">
                        <div class="row">

                            <div class="col-md-5 position-relative">
                                <label>Producto</label>
                                <input type="text"
                                       id="buscarProducto"
                                       class="form-control"
                                       placeholder="Escribe el nombre del producto..."
                                       autocomplete="off"
                                       required>
                                <input type="hidden"
                                       id="idProductoSeleccionado"
                                       name="idProducto">
                                <div id="sugerenciasProducto"
                                     class="list-group"
                                     style="position:absolute; z-index:1000; width:100%;">
                                </div>
                            </div>

                            <div class="col-md-3">
                                <label>Cantidad</label>
                                <input type="number"
                                       min="1"
                                       step="1"
                                       required
                                       value=""
                                       name="cantidad"
                                       id="txtCantidad"
                                       class="form-control">
                            </div>

                            <div class="col-md-2">
                                <br>
                                <button type="submit" class="btn btn-success">Agregar</button>
                            </div>

                        </div>
                    </form>

                    <hr>

                    <!-- TABLA DEL CARRITO -->
                    <table class="table table-bordered table-hover align-middle">
                        <thead>
                            <tr>
                                <th>Producto</th>
                                <th>Cantidad</th>
                                <th>Precio</th>
                                <th>Subtotal</th>
                                <th class="text-center">Acci&oacute;n</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for(int i = 0; i < carrito.size(); i++){
                               BeanCarrito c = carrito.get(i); %>
                            <tr>
                                <td><%=Html.escape(c.getNombreProducto())%></td>
                                <td><%=c.getCantidad()%></td>
                                <td>S/ <%=String.format("%.2f", c.getPrecio())%></td>
                                <td>S/ <%=String.format("%.2f", c.getSubtotal())%></td>
                                <td class="text-center">
                                    <form action="ServletQuitarDetalle" method="post" class="m-0">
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

                    <!-- RESUMEN IGV -->
                    <table class="table table-borderless w-auto ms-auto">
                        <tr>
                            <td>OP. Exonerada:</td>
                            <td class="text-end"><strong>S/ <%=String.format("%.2f", opExonerada)%></strong></td>
                        </tr>
                        <tr>
                            <td>OP. Gravada:</td>
                            <td class="text-end"><strong>S/ <%=String.format("%.2f", opGravada)%></strong></td>
                        </tr>
                        <tr>
                            <td>IGV (18%):</td>
                            <td class="text-end"><strong>S/ <%=String.format("%.2f", igv)%></strong></td>
                        </tr>
                        <tr class="border-top">
                            <td><h5>Total:</h5></td>
                            <td class="text-end"><h5>S/ <%=String.format("%.2f", total)%></h5></td>
                        </tr>
                    </table>

                    <!-- FORMULARIO CONFIRMAR VENTA -->
                    <form action="ServletConfirmarVenta" method="post">

                        <!-- Tipo de comprobante y datos del cliente -->
                        <div class="row mb-3">
                            <div class="col-md-4">
                                <label for="tipoComprobante"><strong>Tipo de comprobante:</strong></label>
                                <select name="tipoComprobante" id="tipoComprobante"
                                        class="form-select"
                                        onchange="cambiarComprobante(this.value)">
                                    <option value="BOLETA" <%= "BOLETA".equals(compTipo) ? "selected" : "" %>>Boleta</option>
                                    <option value="FACTURA" <%= "FACTURA".equals(compTipo) ? "selected" : "" %>>Factura</option>
                                </select>
                            </div>
                        </div>

                        <div class="row mb-3">
                            <div class="col-md-3">
                                <label for="clienteDocumento" id="lblDocumento"><strong>DNI (opcional):</strong></label>
                                <input type="text"
                                       name="clienteDocumento"
                                       id="clienteDocumento"
                                       class="form-control"
                                       maxlength="8"
                                       inputmode="numeric"
                                       autocomplete="off"
                                       placeholder="8 dígitos"
                                       value="<%=Html.escape(compDoc)%>"
                                       oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                            </div>
                            <div class="col-md-4">
                                <label for="clienteNombre" id="lblNombre"><strong>Nombre (opcional):</strong></label>
                                <input type="text"
                                       name="clienteNombre"
                                       id="clienteNombre"
                                       class="form-control"
                                       maxlength="150"
                                       autocomplete="off"
                                       placeholder="Cliente varios"
                                       value="<%=Html.escape(compNombre)%>">
                            </div>
                            <div class="col-md-5" id="divDireccion" style="display:none;">
                                <label for="clienteDireccion"><strong>Dirección:</strong></label>
                                <input type="text"
                                       name="clienteDireccion"
                                       id="clienteDireccion"
                                       class="form-control"
                                       maxlength="200"
                                       autocomplete="off"
                                       placeholder="Dirección fiscal del cliente"
                                       value="<%=Html.escape(compDir)%>">
                            </div>
                        </div>

                        <!-- Método de pago -->
                        <div class="row mb-3">
                            <div class="col-md-4">
                                <label><strong>Método de Pago:</strong></label>
                                <select name="metodoPago" id="metodoPago"
                                        class="form-select"
                                        onchange="mostrarEfectivo(this.value)">
                                    <option value="EFECTIVO"> Efectivo</option>
                                    <option value="YAPE">Yape</option>
                                    <option value="PLIN"> Plin</option>
                                    <option value="TARJETA_DEBITO"> Tarjeta Débito</option>
                                    <option value="TARJETA_CREDITO">Tarjeta Crédito</option>
                                </select>
                            </div>
                        </div>

                        <!-- Monto entregado y vuelto (solo efectivo) -->
                        <div id="divEfectivo" class="row mb-3">
                            <div class="col-md-3">
                                <label><strong>Monto entregado:</strong></label>
                                <input type="number"
							       name="montoEntrega"
							       id="montoEntrega"
							       class="form-control"
							       step="0.05"
							       min="0"
							       placeholder="S/ 0.00"
							       oninput="calcularVuelto(this.value)"
                                       onblur="formatearEntrega(this)">
                            </div>
                            <div class="col-md-3 d-flex align-items-end">
                                <h5>Vuelto: S/ <span id="vuelto">0.00</span></h5>
                            </div>
                        </div>

                        <!-- Referencia del pago electronico (tarjeta o Yape/Plin) -->
                        <div id="divReferencia" class="row mb-3" style="display:none">
                            <div class="col-md-3" id="colUltimos4" style="display:none">
                                <label><strong>Últimos 4 dígitos de la tarjeta:</strong></label>
                                <input type="text" name="txtUltimos4" id="txtUltimos4"
                                       class="form-control" maxlength="4" inputmode="numeric"
                                       placeholder="1234" autocomplete="off">
                            </div>
                            <div class="col-md-3" id="colAutorizacion" style="display:none">
                                <label><strong>Código de autorización:</strong></label>
                                <input type="text" name="txtAutorizacion" id="txtAutorizacion"
                                       class="form-control" maxlength="6"
                                       placeholder="Del voucher" autocomplete="off">
                            </div>
                            <div class="col-md-4" id="colOperacion" style="display:none">
                                <label><strong>Código de operación:</strong></label>
                                <input type="text" name="txtOperacion" id="txtOperacion"
                                       class="form-control" maxlength="20"
                                       placeholder="Código de la app" autocomplete="off">
                            </div>
                        </div>
                        <input type="hidden" id="totalHidden" value="<%=total%>">

                        <button class="btn btn-primary">Confirmar Venta</button>
                        <a href="principal.jsp" class="btn btn-secondary ms-2">Volver</a>

                    </form>

                </div>
            </div>

        </div>
    </div>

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