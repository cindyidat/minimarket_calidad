package servlet;

import java.io.IOException;

import bean.BeanUsuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import mysql.Sql_Producto;
import util.Auditoria;

@WebServlet("/ServletProductoEliminar")
public class ServletProductoEliminar extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession();

        BeanUsuario usuario =
                (BeanUsuario) sesion.getAttribute("usuario");

        boolean esSupervisor =
                (usuario != null)
                && (usuario.getIdRol() == 1 || usuario.getIdRol() == 2);

        boolean autorizadoPorPin =
                sesion.getAttribute("supervisorAutorizoAccion") != null;

        // Si quien está logueado no es Administrador/Jefe Inventario,
        // exige que ya haya validado el PIN de un supervisor en esta
        // misma sesión (lo setea ServletValidarPin). Sin esto, cualquiera
        // podría llamar a esta URL directamente y saltarse el modal de PIN.
        if (!esSupervisor && !autorizadoPorPin) {

            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje",
                    "Esta acción requiere autorización de un supervisor.");

            response.sendRedirect("bandejaProducto.jsp");
            return;
        }

        int id =
                Integer.parseInt(
                request.getParameter("id"));

        Sql_Producto sql =
                new Sql_Producto();

        boolean eliminado = sql.eliminarProducto(id);

        // Se consume la autorización para que no quede reutilizable
        // en otra eliminación sin volver a pedir el PIN.
        sesion.removeAttribute("supervisorAutorizoAccion");

        if (eliminado) {
        	Auditoria.registrar(sesion, "Eliminó producto ID: " + id);
            sesion.setAttribute("tipo", "success");
            sesion.setAttribute("mensaje", "Producto eliminado correctamente.");
        } else {
            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje",
                    "No se puede eliminar este producto porque tiene "
                    + "ventas, lotes o mermas asociadas.");
        }

        response.sendRedirect(
                "bandejaProducto.jsp");
    }
}