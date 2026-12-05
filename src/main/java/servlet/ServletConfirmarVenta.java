/*
 * ==========================================================================
 * CÓDIGO REFACTORIZADO (Semana 12)
 * Archivo : servlet/ServletConfirmarVenta.java  (CU06 Registrar venta)
 *
 * Motivo  : doPost tenía ~200 líneas y hacía todo a la vez (validar el
 *           comprobante, calcular IGV y vuelto, guardar la venta, descontar
 *           stock, armar mensajes). Era difícil de leer, de probar y de
 *           modificar sin romper otra parte.
 *
 * Cambios :
 *  1. Validación de boleta/factura  -> clase nueva util/ValidadorComprobante.
 *  2. Cálculo de IGV, total, vuelto -> clase nueva util/CalculadoraVenta.
 *  3. Registro de detalle + stock   -> método privado
 *                                      registrarDetalleYDescontarStock().
 *  4. Armado del mensaje final      -> método privado
 *                                      guardarMensajeResultado().
 *  5. Texto fijo "EFECTIVO"         -> constante CalculadoraVenta.PAGO_EFECTIVO.
 *
 * Comportamiento: IGUAL que la versión original (mismas reglas, mismos
 * mensajes, mismos redondeos). Solo cambió la estructura del código.
 * ==========================================================================
 */
package servlet;

import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import util.Auditoria;
import util.CalculadoraVenta;
import util.ValidadorComprobante;
import util.ValidadorPago;

import bean.BeanCarrito;
import bean.BeanDetalleVenta;
import bean.BeanProducto;
import bean.BeanUsuario;
import bean.BeanVenta;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import mysql.Sql_DetalleVenta;
import mysql.Sql_Lote;
import mysql.Sql_Producto;
import mysql.Sql_Venta;

@WebServlet("/ServletConfirmarVenta")
public class ServletConfirmarVenta extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession(false);

        if (sesion == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        BeanUsuario usuario =
                (BeanUsuario) sesion.getAttribute("usuario");

        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        ArrayList<BeanCarrito> carrito =
                (ArrayList<BeanCarrito>) sesion.getAttribute("carrito");

        if (carrito == null || carrito.isEmpty()) {
            response.sendRedirect("ventaDetalle.jsp");
            return;
        }

        // ── MÉTODO DE PAGO ──────────────────────────────
        String metodoPago = request.getParameter("metodoPago");
        if (metodoPago == null || metodoPago.isEmpty()) {
            metodoPago = CalculadoraVenta.PAGO_EFECTIVO;
        }

        // ── COMPROBANTE: TIPO Y DATOS DEL CLIENTE ───────
        // CÓDIGO REFACTORIZADO: antes había aquí ~55 líneas de if/else con las
        // reglas de DNI, RUC, razón social y longitudes. Ahora se delega en
        // ValidadorComprobante (mismas reglas y mismos mensajes).
        ValidadorComprobante.Resultado comprobante = ValidadorComprobante.validar(
                request.getParameter("tipoComprobante"),
                request.getParameter("clienteDocumento"),
                request.getParameter("clienteNombre"),
                request.getParameter("clienteDireccion"));

        String tipoComprobante  = comprobante.getTipo();
        String clienteDocumento = comprobante.getDocumento();
        String clienteNombre    = comprobante.getNombre();
        String clienteDireccion = comprobante.getDireccion();

        if (!comprobante.esValido()) {
            // No se confirma la venta: el carrito se mantiene y se devuelven los datos al formulario
            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje", comprobante.getError());
            sesion.setAttribute("compTipo", tipoComprobante);
            sesion.setAttribute("compDoc", clienteDocumento);
            sesion.setAttribute("compNombre", clienteNombre);
            sesion.setAttribute("compDir", clienteDireccion);
            response.sendRedirect("ventaDetalle.jsp");
            return;
        }

        // ── CALCULAR IGV, TOTAL Y VUELTO ────────────────
        // CÓDIGO REFACTORIZADO: antes eran dos bloques con un for, redondeos
        // y Double.parseDouble escritos aquí mismo. Ahora se delega en
        // CalculadoraVenta.
        CalculadoraVenta calculo = new CalculadoraVenta(carrito);

        double opGravada   = calculo.getOpGravada();
        double opExonerada = calculo.getOpExonerada();
        double igv         = calculo.getIgv();
        double total       = calculo.getTotal();

        // ── REFERENCIA DEL PAGO (tarjeta / Yape / Plin) ─
        String referenciaPago;
        try {
            referenciaPago = ValidadorPago.referencia(metodoPago,
                    request.getParameter("txtUltimos4"),
                    request.getParameter("txtAutorizacion"),
                    request.getParameter("txtOperacion"));
        } catch (IllegalArgumentException ex) {
            volverConError(sesion, response, ex.getMessage());
            return;
        }

        // ── DNI OBLIGATORIO EN BOLETAS GRANDES ──────────
        if (ValidadorComprobante.BOLETA.equals(tipoComprobante)
                && total > CalculadoraVenta.LIMITE_BOLETA_SIN_IDENTIFICAR
                && clienteDocumento.isEmpty()) {
            volverConError(sesion, response, "Para ventas mayores a S/ "
                    + (int) CalculadoraVenta.LIMITE_BOLETA_SIN_IDENTIFICAR
                    + " debe identificar al cliente con su DNI.");
            return;
        }

        double vuelto = CalculadoraVenta.calcularVuelto(
                metodoPago,
                request.getParameter("montoEntrega"),
                total);

        // ── REGISTRAR VENTA ─────────────────────────────
        BeanVenta venta = new BeanVenta();
        venta.setFechaVenta(LocalDate.now().toString());
        venta.setHoraVenta(LocalTime.now().format(DateTimeFormatter.ofPattern("HH:mm:ss")));
        venta.setTotal(total);
        venta.setIgv(igv);
        venta.setMetodoPago(metodoPago);
        venta.setReferenciaPago(referenciaPago);
        venta.setVuelto(vuelto);
        venta.setIdUsuario(usuario.getIdUsuario());
        venta.setTipoComprobante(tipoComprobante);
        venta.setClienteDocumento(clienteDocumento.isEmpty() ? null : clienteDocumento);
        venta.setClienteNombre(clienteNombre);
        venta.setClienteDireccion(clienteDireccion.isEmpty() ? null : clienteDireccion);

        Sql_Venta sqlVenta = new Sql_Venta();
        int idVenta = sqlVenta.registrarVentaRetornandoId(venta);

        if (idVenta == 0) {
            // No se registró la venta ni se consumió ningún número de comprobante
            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje",
                    "No se pudo registrar la venta. Intente nuevamente.");
            response.sendRedirect("ventaDetalle.jsp");
            return;
        }

        // ── REGISTRAR DETALLE + ACTUALIZAR STOCK ────────
        // CÓDIGO REFACTORIZADO: el for con detalle, stock y FEFO pasó a un
        // método privado (ver registrarDetalleYDescontarStock más abajo).
        AvisoStock avisoStock = registrarDetalleYDescontarStock(idVenta, carrito);

        // ── LIMPIAR CARRITO ──────────────────────────────
        sesion.removeAttribute("carrito");

        // ── GUARDAR DATOS DEL COMPROBANTE EN SESIÓN ─────
        sesion.setAttribute("idVenta",      idVenta);
        sesion.setAttribute("opGravada",    opGravada);
        sesion.setAttribute("opExonerada",  opExonerada);
        sesion.setAttribute("igv",          igv);
        sesion.setAttribute("total",        total);
        sesion.setAttribute("metodoPago",   metodoPago);
        sesion.setAttribute("vuelto",       vuelto);
        sesion.setAttribute("comprobanteTipo",      tipoComprobante);
        sesion.setAttribute("comprobanteNumero",    venta.getNumeroComprobante());
        sesion.setAttribute("comprobanteDocumento", clienteDocumento);
        sesion.setAttribute("comprobanteCliente",   clienteNombre);
        sesion.setAttribute("comprobanteDireccion", clienteDireccion);

        // ── MENSAJE DE RESULTADO ─────────────────────────
        // CÓDIGO REFACTORIZADO: antes eran ~20 líneas de if/else aquí mismo.
        guardarMensajeResultado(sesion, venta, avisoStock);

        Auditoria.registrar(sesion, "Confirmó venta por S/. " + total
                + " - " + venta.getNombreTipoComprobante() + " "
                + venta.getNumeroComprobante());
        response.sendRedirect("comprobante.jsp?idVenta=" + idVenta);
    }

    /**
     * Guarda el detalle de cada ítem, descuenta el stock (total y por lotes
     * FEFO) y detecta si algún producto quedó en stock mínimo.
     *
     * CÓDIGO REFACTORIZADO: extraído de doPost sin cambiar la lógica. Igual que
     * antes, si varios productos quedan bajo el mínimo se informa el último.
     *
     * @return datos del producto en stock bajo, o null si ninguno lo está.
     */
    private AvisoStock registrarDetalleYDescontarStock(int idVenta,
                                                       ArrayList<BeanCarrito> carrito) {

        Sql_DetalleVenta sqlDetalle  = new Sql_DetalleVenta();
        Sql_Producto     sqlProducto = new Sql_Producto();
        Sql_Lote         sqlLote     = new Sql_Lote();

        AvisoStock aviso = null;

        for (BeanCarrito item : carrito) {

            BeanDetalleVenta detalle = new BeanDetalleVenta();
            detalle.setIdVenta(idVenta);
            detalle.setIdProducto(item.getIdProducto());
            detalle.setCantidad(item.getCantidad());
            detalle.setPrecio(item.getPrecio());
            detalle.setSubtotal(item.getSubtotal());

            sqlDetalle.registrarDetalle(detalle);

            sqlProducto.actualizarStock(
                    item.getIdProducto(),
                    item.getCantidad());

            sqlLote.descontarStockFEFO(
                    item.getIdProducto(),
                    item.getCantidad());

            BeanProducto producto =
                    sqlProducto.buscarProducto(item.getIdProducto());

            if (producto.getStock() <= producto.getStockMinimo()) {
                aviso = new AvisoStock(
                        producto.getNombreProducto(),
                        producto.getStock(),
                        producto.getStockMinimo());
            }
        }

        return aviso;
    }

    /**
     * Deja en sesión el mensaje que verá el cajero: éxito, o advertencia si
     * algún producto quedó en stock mínimo.
     *
     * CÓDIGO REFACTORIZADO: extraído de doPost, mismos textos que antes.
     */
    private void guardarMensajeResultado(HttpSession sesion,
                                         BeanVenta venta,
                                         AvisoStock aviso) {

        String textoComprobante = venta.getNombreTipoComprobante() + " "
                + venta.getNumeroComprobante() + " emitida.";

        if (aviso != null) {
            sesion.setAttribute("tipo", "warning");
            sesion.setAttribute("mensaje",
                    "Venta registrada correctamente. " + textoComprobante
                    + " El producto \"" + aviso.nombreProducto
                    + "\" quedó con " + aviso.stockActual
                    + " unidades (Stock mínimo: " + aviso.stockMinimo
                    + "). Se recomienda realizar un nuevo pedido al proveedor.");
        } else {
            sesion.setAttribute("tipo", "success");
            sesion.setAttribute("mensaje",
                    "Venta registrada correctamente. " + textoComprobante);
        }
    }

    /** Datos del producto que quedó en stock mínimo tras la venta. */
    private static class AvisoStock {

        final String nombreProducto;
        final int stockActual;
        final int stockMinimo;

        AvisoStock(String nombreProducto, int stockActual, int stockMinimo) {
            this.nombreProducto = nombreProducto;
            this.stockActual = stockActual;
            this.stockMinimo = stockMinimo;
        }
    }

    /** Devuelve al formulario de venta con un mensaje de error; el carrito se mantiene. */
    private void volverConError(HttpSession sesion, HttpServletResponse response, String mensaje)
            throws IOException {
        sesion.setAttribute("tipo", "error");
        sesion.setAttribute("mensaje", mensaje);
        response.sendRedirect("ventaDetalle.jsp");
    }
}
