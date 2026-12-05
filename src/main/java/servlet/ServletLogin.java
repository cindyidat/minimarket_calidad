package servlet;

import java.io.IOException;

import bean.BeanUsuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import mysql.Sql_Auditoria;
import mysql.Sql_Usuario;
import util.LoginIntentos;

@WebServlet("/ServletLogin")
public class ServletLogin extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String usuario =
                request.getParameter("txtUsuario");

        String clave =
                request.getParameter("txtClave");

        // Si este usuario ya esta bloqueado por demasiados intentos
        // fallidos recientes, ni siquiera se consulta la BD.
        if (LoginIntentos.estaBloqueado(usuario)) {

            long minutos = LoginIntentos.minutosRestantes(usuario);

            new Sql_Auditoria().registrar(
                    usuario,
                    "Intento de login bloqueado temporalmente "
                    + "por demasiados intentos fallidos");

            response.sendRedirect(
                    "login.jsp?bloqueado=1&minutos=" + minutos);
            return;
        }

        Sql_Usuario sql =
                new Sql_Usuario();

        BeanUsuario user =
                sql.validarUsuario(usuario, clave);

        if (user != null) {

            LoginIntentos.registrarExito(usuario);

            HttpSession sesion =
                    request.getSession();

            sesion.setAttribute("usuario", user);

            new Sql_Auditoria().registrar(
                    user.getUsuario(),
                    "Inició sesión");

            response.sendRedirect("principal.jsp");

        } else {

            LoginIntentos.registrarFallo(usuario);

            new Sql_Auditoria().registrar(
                    usuario,
                    "Intento de login fallido");

            response.sendRedirect("login.jsp?error=1");
        }
    }
}