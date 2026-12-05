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

/**
 * Cambia la cantidad de un producto que ya esta en el carrito.
 * Valida la cantidad en el servidor y que no supere el stock disponible
 * (sumando las otras lineas del mismo producto).
 */
@WebServlet("/ServletEditarDetalle")
public class ServletEditarDetalle extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @SuppressWarnings("unchecked")
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession();

        ArrayList<BeanCarrito> carrito =
                (ArrayList<BeanCarrito>) sesion.getAttribute("carrito");

        String error = null;
        int indice = -1;
        int cantidad = 0;

        try {
            indice = Integer.parseInt(request.getParameter("indice").trim());
        } catch (Exception e) {
            error = "No se pudo identificar el producto a editar.";
        }

        if (error == null) {
            try {
                cantidad = Integer.parseInt(request.getParameter("cantidad").trim());
            } catch (Exception e) {
                error = "Ingrese una cantidad v\u00e1lida (n\u00famero entero).";
            }
        }

        if (error == null && cantidad < 1) {
            error = "La cantidad debe ser mayor o igual a 1.";
        }

        if (error == null && (carrito == null || indice < 0 || indice >= carrito.size())) {
            error = "No se pudo identificar el producto a editar.";
        }

        if (error == null) {
            BeanCarrito item = carrito.get(indice);

            // Stock real del producto
            BeanProducto producto =
                    new Sql_Producto().buscarProducto(item.getIdProducto());

            // Unidades del mismo producto en OTRAS lineas del carrito
            int otrasLineas = 0;
            for (int i = 0; i < carrito.size(); i++) {
                if (i != indice && carrito.get(i).getIdProducto() == item.getIdProducto()) {
                    otrasLineas += carrito.get(i).getCantidad();
                }
            }

            if (producto.getNombreProducto() == null) {
                error = "El producto ya no est\u00e1 disponible.";
            } else if (otrasLineas + cantidad > producto.getStock()) {
                int maximo = producto.getStock() - otrasLineas;
                error = "Stock insuficiente. Solo puedes llevar hasta " + maximo
                        + " unidades de \"" + producto.getNombreProducto() + "\".";
            } else {
                item.setCantidad(cantidad);
                item.setSubtotal(cantidad * item.getPrecio());
                sesion.setAttribute("carrito", carrito);
                sesion.setAttribute("tipo", "success");
                sesion.setAttribute("mensaje", "Cantidad actualizada.");
            }
        }

        if (error != null) {
            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje", error);
        }

        response.sendRedirect("ventaDetalle.jsp");
    }
}
