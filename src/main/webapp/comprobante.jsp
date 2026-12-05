<%@ page language="java" contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1"%>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="bean.BeanComprobante" %>
<%@ page import="bean.BeanVenta" %>
<%@ page import="mysql.Sql_Comprobante" %>
<%@ page import="util.Empresa" %>
<%@ page import="util.Html" %>
<%@ page import="util.NumeroALetras" %>

<%
// CARGAR EL COMPROBANTE DE LA VENTA
int idVenta = 0;
try {
    idVenta = Integer.parseInt(request.getParameter("idVenta"));
} catch (Exception e) {
    idVenta = 0;
}

BeanComprobante comp = (idVenta > 0) ? new Sql_Comprobante().obtener(idVenta) : null;

if (comp == null) {
    response.sendRedirect("ventaDetalle.jsp");
    return;
}

BeanVenta v = comp.getVenta();

boolean esFactura = "FACTURA".equals(v.getTipoComprobante());
String tituloComprobante = esFactura ? "FACTURA ELECTR&Oacute;NICA" : "BOLETA DE VENTA ELECTR&Oacute;NICA";
String etiquetaDocumento = esFactura ? "RUC" : "DNI";

// Fecha dd/MM/yyyy y hora
String fecha = v.getFechaVenta();
try {
    fecha = LocalDate.parse(v.getFechaVenta()).format(DateTimeFormatter.ofPattern("dd/MM/yyyy"));
} catch (Exception e) { }
String hora = (v.getHoraVenta() != null) ? v.getHoraVenta() : "";
if (hora.length() > 8) { hora = hora.substring(0, 8); }

// Cliente
String docCliente = (v.getClienteDocumento() == null || v.getClienteDocumento().isEmpty())
        ? "-" : v.getClienteDocumento();
String nombreCliente = (v.getClienteNombre() == null || v.getClienteNombre().isEmpty())
        ? "CLIENTE VARIOS" : v.getClienteNombre();
String dirCliente = (v.getClienteDireccion() == null || v.getClienteDireccion().isEmpty())
        ? "-" : v.getClienteDireccion();

// Método de pago
String metodo = v.getMetodoPago();
String metodoTexto;
if ("YAPE".equals(metodo)) { metodoTexto = "Yape"; }
else if ("PLIN".equals(metodo)) { metodoTexto = "Plin"; }
else if ("TARJETA_DEBITO".equals(metodo)) { metodoTexto = "Tarjeta de d&eacute;bito"; }
else if ("TARJETA_CREDITO".equals(metodo)) { metodoTexto = "Tarjeta de cr&eacute;dito"; }
else { metodoTexto = "Efectivo"; }
boolean esEfectivo = "EFECTIVO".equals(metodo);

request.setAttribute("paginaActiva", "venta");
request.setAttribute("tituloPagina", "Panel Administrativo");
%>

<!DOCTYPE html>
<html lang="es">
<head>
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta charset="ISO-8859-1">
<title><%= v.getNombreTipoComprobante() %> <%= v.getNumeroComprobante() %></title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<link href="css/estilo.css" rel="stylesheet">
<style>
    .comprobante {
        max-width: 780px;
        margin: 0 auto;
        background: #fff;
        border: 1px solid #cfd4da;
        border-radius: 6px;
        padding: 28px 32px;
        color: #212529;
        font-size: 14px;
    }
    .comprobante .empresa h3 { font-weight: 800; margin-bottom: 4px; }
    .comprobante .empresa p  { margin: 0; font-size: 13px; color: #495057; }
    .comprobante .caja-numero {
        border: 2px solid #212529;
        border-radius: 6px;
        text-align: center;
        padding: 12px 10px;
        min-width: 250px;
    }
    .comprobante .caja-numero .ruc    { font-weight: 700; font-size: 15px; }
    .comprobante .caja-numero .tipo   { font-weight: 800; font-size: 15px; margin: 6px 0; }
    .comprobante .caja-numero .numero { font-weight: 800; font-size: 17px; letter-spacing: .5px; }
    .comprobante .datos td { padding: 2px 0; vertical-align: top; }
    .comprobante .datos td:first-child { width: 150px; font-weight: 700; }
    .comprobante table.detalle { width: 100%; border-collapse: collapse; margin-top: 4px; }
    .comprobante table.detalle th {
        border-top: 1px solid #212529;
        border-bottom: 1px solid #212529;
        padding: 6px 8px;
        font-size: 13px;
        background: transparent;
        color: #212529;
    }
    .comprobante table.detalle td { padding: 5px 8px; border-bottom: 1px solid #e9ecef; }
    .comprobante .totales td { padding: 2px 0; }
    .comprobante .totales tr.total td { border-top: 1px solid #212529; font-size: 16px; font-weight: 800; padding-top: 6px; }
    .comprobante .son { font-weight: 700; margin-top: 14px; }
    .comprobante .pie { text-align: center; font-size: 12.5px; color: #495057; margin-top: 18px; border-top: 1px dashed #adb5bd; padding-top: 12px; }

    /* ===== VISTA DE IMPRESION: solo el comprobante, sin menu ni botones ===== */
    @page { size: A4; margin: 0; }

    <% if (!esFactura) { %>
    /* Boleta: ticket de 80 mm. En pantalla no se ve; solo al imprimir. */
    @page { size: 80mm auto; margin: 2mm; }
    .ticket { display: none; }
    @media print {
        .comprobante { display: none !important; }
        .ticket {
            display: block !important;
            width: 74mm;
            margin: 0 auto;
            font-family: 'Courier New', Courier, monospace;
            font-size: 13px;
            line-height: 1.3;
            color: #000;
        }
        .ticket .c { text-align: center; }
        .ticket .r { display: flex; justify-content: space-between; }
        .ticket .b { font-weight: 700; }
        .ticket hr { border: 0; border-top: 1px dashed #000; margin: 4px 0; }
        .ticket .qr svg { width: 34mm; height: 34mm; display: block; margin: 4px auto; }
        .ticket .qr small { display: block; text-align: center; font-size: 10px; }
    }
    <% } %>

    @media print {
        html, body {
            background: #fff !important;
            -webkit-print-color-adjust: exact;
            print-color-adjust: exact;
        }
        .sidebar,
        .header-bienvenida,
        .no-imprimir,
        .swal2-container {
            display: none !important;
        }
        body .row > .contenido-principal {
            flex: 0 0 100% !important;
            width: 100% !important;
            max-width: 100% !important;
            margin: 0 !important;
            padding: 0 !important;
        }
        .card-resumen {
            border: none !important;
            box-shadow: none !important;
            background: transparent !important;
        }
        .card-resumen > .card-body { padding: 0 !important; }
        .comprobante {
            border: none !important;
            border-radius: 0 !important;
            max-width: 175mm !important;
            margin: 14mm auto 0 !important;
            padding: 0 !important;
        }
    }
</style>
</head>

<body>

<div class="container-fluid">
    <div class="row">

        <%@ include file="header.jsp" %>

            <div class="card card-resumen">
                <div class="card-body">

                    <div class="d-flex justify-content-between align-items-center flex-wrap mb-3 gap-2 no-imprimir">
                        <h2 class="mb-0"><%= v.getNombreTipoComprobante() %> emitida</h2>
                        <div>
                            <button type="button" class="btn btn-warning fw-bold" onclick="window.print()">
                                <i class="bi bi-printer-fill"></i> Imprimir <%= esFactura ? "factura" : "boleta" %>
                            </button>
                            <a href="ventaDetalle.jsp" class="btn btn-primary ms-2">
                                <i class="bi bi-cart-plus"></i> Nueva venta
                            </a>
                            <a href="principal.jsp" class="btn btn-secondary ms-2">Volver</a>
                        </div>
                    </div>

                    <% if (!esFactura) { %>
                    <div class="ticket">
                        <div class="c b"><%= Empresa.RAZON_SOCIAL %></div>
                        <div class="c">RUC <%= Empresa.RUC %></div>
                        <div class="c"><%= Empresa.DIRECCION %></div>
                        <div class="c">Tel: <%= Empresa.TELEFONO %></div>
                        <hr>
                        <div class="c b">BOLETA DE VENTA ELECTR&Oacute;NICA</div>
                        <div class="c b"><%= v.getNumeroComprobante() %></div>
                        <div class="c">DEMOSTRACI&Oacute;N - SIN VALIDEZ TRIBUTARIA</div>
                        <hr>
                        <div>Fecha: <%= fecha %> <%= hora %></div>
                        <div>Cajero: <%= Html.escape(comp.getCajero()) %></div>
                        <div>Cliente: <%= Html.escape(nombreCliente) %></div>
                        <% if (!"-".equals(docCliente)) { %>
                        <div>DNI: <%= Html.escape(docCliente) %></div>
                        <% } %>
                        <hr>
                        <% for (BeanComprobante.Linea l : comp.getLineas()) { %>
                        <div><%= l.getCantidad() %> x <%= String.format("%.2f", l.getPrecio()) %></div>
                        <div class="r"><span><%= Html.escape(l.getDescripcion()) %></span><span><%= String.format("%.2f", l.getSubtotal()) %></span></div>
                        <% } %>
                        <hr>
                        <div class="r"><span>Op. Gravada</span><span>S/ <%= String.format("%.2f", comp.getOpGravada()) %></span></div>
                        <div class="r"><span>Op. Exonerada</span><span>S/ <%= String.format("%.2f", comp.getOpExonerada()) %></span></div>
                        <div class="r"><span>I.G.V. (18%)</span><span>S/ <%= String.format("%.2f", v.getIgv()) %></span></div>
                        <div class="r b"><span>TOTAL A PAGAR</span><span>S/ <%= String.format("%.2f", v.getTotal()) %></span></div>
                        <div>SON: <%= NumeroALetras.convertir(v.getTotal()) %></div>
                        <hr>
                        <div class="r"><span>Forma de pago</span><span><%= metodoTexto %></span></div>
                        <% if (v.getReferenciaPago() != null) { %>
                        <div>Ref: <%= Html.escape(v.getReferenciaPago()) %></div>
                        <% } %>
                        <% if (esEfectivo) { %>
                        <div class="r"><span>Efectivo recibido</span><span>S/ <%= String.format("%.2f", v.getTotal() + v.getVuelto()) %></span></div>
                        <div class="r"><span>Vuelto</span><span>S/ <%= String.format("%.2f", v.getVuelto()) %></span></div>
                        <% } %>
                        <hr>
                        <div class="qr"><%= util.QrDemo.svg(String.valueOf(v.getIdVenta())) %><small>QR DE DEMOSTRACI&Oacute;N</small></div>
                        <div class="c">Representaci&oacute;n impresa de prueba.</div>
                        <div class="c">Sistema acad&eacute;mico, sin validez tributaria.</div>
                        <div class="c">&iexcl;Gracias por su compra!</div>
                    </div>
                    <% } %>

                    <!-- ===================== COMPROBANTE ===================== -->
                    <div class="comprobante" id="comprobante">

                        <div class="d-flex justify-content-between align-items-start flex-wrap gap-3">

                            <div class="empresa">
                                <h3 class="h5"><%= Empresa.RAZON_SOCIAL %></h3>
                                <p><%= Empresa.NOMBRE_COMERCIAL %></p>
                                <p><%= Empresa.DIRECCION %></p>
                                <p>Tel&eacute;fono: <%= Empresa.TELEFONO %></p>
                            </div>

                            <div class="caja-numero">
                                <div class="ruc">R.U.C. <%= Empresa.RUC %></div>
                                <div class="tipo"><%= tituloComprobante %></div>
                                <div class="numero"><%= v.getNumeroComprobante() %></div>
                            </div>

                        </div>

                        <hr>

                        <table class="datos">
                            <tr>
                                <td>Fecha de emisi&oacute;n:</td>
                                <td><%= fecha %> &nbsp; <%= hora %></td>
                            </tr>
                            <tr>
                                <td>Cajero:</td>
                                <td><%= Html.escape(comp.getCajero()) %></td>
                            </tr>
                            <tr>
                                <td><%= esFactura ? "Raz&oacute;n social:" : "Cliente:" %></td>
                                <td><%= Html.escape(nombreCliente) %></td>
                            </tr>
                            <tr>
                                <td><%= etiquetaDocumento %>:</td>
                                <td><%= Html.escape(docCliente) %></td>
                            </tr>
                            <% if (esFactura) { %>
                            <tr>
                                <td>Direcci&oacute;n:</td>
                                <td><%= Html.escape(dirCliente) %></td>
                            </tr>
                            <% } %>
                            <tr>
                                <td>Moneda:</td>
                                <td>Soles</td>
                            </tr>
                        </table>

                        <table class="detalle mt-3">
                            <thead>
                                <tr>
                                    <th style="width:70px;" class="text-center">Cant.</th>
                                    <th>Descripci&oacute;n</th>
                                    <th style="width:110px;" class="text-end">P. Unit.</th>
                                    <th style="width:110px;" class="text-end">Importe</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (BeanComprobante.Linea l : comp.getLineas()) { %>
                                <tr>
                                    <td class="text-center"><%= l.getCantidad() %></td>
                                    <td><%= Html.escape(l.getDescripcion()) %></td>
                                    <td class="text-end"><%= String.format("%.2f", l.getPrecio()) %></td>
                                    <td class="text-end"><%= String.format("%.2f", l.getSubtotal()) %></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>

                        <div class="d-flex justify-content-end mt-3">
                            <table class="totales" style="min-width:260px;">
                                <tr>
                                    <td>Op. Gravada</td>
                                    <td class="text-end">S/ <%= String.format("%.2f", comp.getOpGravada()) %></td>
                                </tr>
                                <tr>
                                    <td>Op. Exonerada</td>
                                    <td class="text-end">S/ <%= String.format("%.2f", comp.getOpExonerada()) %></td>
                                </tr>
                                <tr>
                                    <td>IGV (18%)</td>
                                    <td class="text-end">S/ <%= String.format("%.2f", v.getIgv()) %></td>
                                </tr>
                                <tr class="total">
                                    <td>TOTAL</td>
                                    <td class="text-end">S/ <%= String.format("%.2f", v.getTotal()) %></td>
                                </tr>
                            </table>
                        </div>

                        <div class="son">SON: <%= NumeroALetras.convertir(v.getTotal()) %></div>

                        <table class="datos mt-3">
                            <tr>
                                <td>Forma de pago:</td>
                                <td><%= metodoTexto %></td>
                            </tr>
                            <% if (v.getReferenciaPago() != null) { %>
                            <tr>
                                <td>Referencia:</td>
                                <td><%= Html.escape(v.getReferenciaPago()) %></td>
                            </tr>
                            <% } %>
                            <% if (esEfectivo) { %>
                            <tr>
                                <td>Efectivo recibido:</td>
                                <td>S/ <%= String.format("%.2f", v.getTotal() + v.getVuelto()) %></td>
                            </tr>
                            <tr>
                                <td>Vuelto:</td>
                                <td>S/ <%= String.format("%.2f", v.getVuelto()) %></td>
                            </tr>
                            <% } %>
                        </table>

                        <div class="pie">
                            Representaci&oacute;n impresa de la <%= esFactura ? "Factura Electr&oacute;nica" : "Boleta de Venta Electr&oacute;nica" %><br>
                            &iexcl;Gracias por su compra!
                        </div>

                    </div>
                    <!-- ======================================================= -->

                </div>
            </div>

        </div>
    </div>

<% if ("1".equals(request.getParameter("imprimir"))) { %>
<script>
    // Reimpresion desde el reporte de ventas: abre el cuadro de impresion
    window.addEventListener("load", function () {
        setTimeout(function () { window.print(); }, 300);
    });
</script>
<% } %>

<%
// Mensaje de la venta (por ejemplo, alerta de stock bajo)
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
