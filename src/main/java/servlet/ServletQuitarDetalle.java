package servlet;

import java.io.IOException;
import java.util.ArrayList;

import bean.BeanCarrito;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/ServletQuitarDetalle")
public class ServletQuitarDetalle extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @SuppressWarnings("unchecked")
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession();

        ArrayList<BeanCarrito> carrito =
                (ArrayList<BeanCarrito>) sesion.getAttribute("carrito");

        try {
            int indice = Integer.parseInt(request.getParameter("indice").trim());

            if (carrito != null && indice >= 0 && indice < carrito.size()) {
                carrito.remove(indice);
                sesion.setAttribute("carrito", carrito);
            }
        } catch (Exception e) {
            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje", "No se pudo quitar el producto.");
        }

        response.sendRedirect("ventaDetalle.jsp");
    }
}
