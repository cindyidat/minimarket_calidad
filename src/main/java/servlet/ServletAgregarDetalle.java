/*
 * ==========================================================================
 * CÓDIGO REFACTORIZADO (Semana 12)
 * Archivo : servlet/ServletAgregarDetalle.java  (CU06 Registrar venta)
 *
 * Motivo  : doPost mezclaba validaciones, la suma del carrito y el armado
 *           del mensaje de error en un solo bloque largo.
 *
 * Cambios : se extrajeron dos métodos privados con nombre claro:
 *           cantidadEnCarrito() y mensajeStockInsuficiente().
 *
 * Comportamiento: IGUAL que la versión original (mismas validaciones y
 * mismos mensajes).
 * ==========================================================================
 */
package servlet;

import java.io.IOException;
import java.util.ArrayList;

import bean.BeanCarrito;
import bean.BeanProducto;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import mysql.Sql_Producto;

@WebServlet("/ServletAgregarDetalle")
public class ServletAgregarDetalle extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion =
                request.getSession();

        // VALIDAR PRODUCTO Y CANTIDAD (en el servidor, no solo en el HTML)
        int idProducto = 0;
        int cantidad   = 0;
        String errorEntrada = null;

        try {
            idProducto = Integer.parseInt(
                    request.getParameter("idProducto").trim());
        } catch (Exception e) {
            errorEntrada = "Seleccione un producto de la lista de sugerencias.";
        }

        if (errorEntrada == null) {
            try {
                cantidad = Integer.parseInt(
                        request.getParameter("cantidad").trim());
            } catch (Exception e) {
                errorEntrada = "Ingrese una cantidad v\u00e1lida (n\u00famero entero).";
            }
        }

        if (errorEntrada == null && cantidad < 1) {
            errorEntrada = "La cantidad debe ser mayor o igual a 1.";
        }

        if (errorEntrada != null) {
            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje", errorEntrada);
            response.sendRedirect("ventaDetalle.jsp");
            return;
        }

        Sql_Producto sqlProducto =
                new Sql_Producto();

        BeanProducto producto =
                sqlProducto.buscarProducto(idProducto);

        // El producto debe existir y estar activo
        if (producto.getNombreProducto() == null
                || !"ACTIVO".equals(producto.getEstado())) {
            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje",
                    "El producto seleccionado no est\u00e1 disponible.");
            response.sendRedirect("ventaDetalle.jsp");
            return;
        }

        ArrayList<BeanCarrito> carrito =
                (ArrayList<BeanCarrito>)
                sesion.getAttribute("carrito");

        if (carrito == null) {
            carrito = new ArrayList<BeanCarrito>();
        }

        // SUMAR LO QUE YA ESTÁ EN EL CARRITO PARA ESTE PRODUCTO
        // CÓDIGO REFACTORIZADO: el for pasó al método cantidadEnCarrito()
        int cantidadEnCarrito = cantidadEnCarrito(carrito, idProducto);

        int cantidadTotal = cantidadEnCarrito + cantidad;

        // VALIDAR STOCK DISPONIBLE
        if (cantidadTotal > producto.getStock()) {
            sesion.setAttribute("tipo", "error");
            // CÓDIGO REFACTORIZADO: el armado del texto pasó a mensajeStockInsuficiente()
            sesion.setAttribute("mensaje",
                    mensajeStockInsuficiente(producto, cantidadEnCarrito));
            response.sendRedirect("ventaDetalle.jsp");
            return;
        }

        // CREAR ITEM DEL CARRITO
        BeanCarrito item = new BeanCarrito();
        item.setIdProducto(producto.getIdProducto());
        item.setNombreProducto(producto.getNombreProducto());
        item.setCantidad(cantidad);
        item.setPrecio(producto.getPrecioVenta());
        item.setSubtotal(cantidad * producto.getPrecioVenta());
        item.setTipoIgv(producto.getTipoIgv()); // ← nuevo

        carrito.add(item);

        sesion.setAttribute("carrito", carrito);

        response.sendRedirect("ventaDetalle.jsp");
    }

    /**
     * Suma las unidades de un producto que ya están en el carrito.
     * CÓDIGO REFACTORIZADO: extraído de doPost sin cambiar la lógica.
     */
    private int cantidadEnCarrito(ArrayList<BeanCarrito> carrito, int idProducto) {

        int cantidad = 0;

        for (BeanCarrito item : carrito) {
            if (item.getIdProducto() == idProducto) {
                cantidad += item.getCantidad();
            }
        }

        return cantidad;
    }

    /**
     * Arma el mensaje de "Stock insuficiente" (indica cuántas unidades ya hay
     * en el carrito, si corresponde).
     * CÓDIGO REFACTORIZADO: extraído de doPost, mismo texto que antes.
     */
    private String mensajeStockInsuficiente(BeanProducto producto, int cantidadEnCarrito) {

        return "Stock insuficiente. Solo hay "
                + producto.getStock()
                + " unidades disponibles del producto \""
                + producto.getNombreProducto()
                + "\""
                + (cantidadEnCarrito > 0
                    ? " (ya tienes " + cantidadEnCarrito + " en el carrito)."
                    : ".");
    }
}
