package filtro;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Filtro centralizado que evita que el usuario vea la pantalla de
 * error de Tomcat cuando un formulario llega con un campo numerico
 * vacio o invalido (por ejemplo, deja en blanco el precio o el
 * stock al registrar un producto).
 *
 * Sin este filtro, cada servlet que hace Integer.parseInt(...) o
 * Double.parseDouble(...) directamente lanza una excepcion sin
 * control (NumberFormatException) y el usuario ve una pagina de
 * error fea en vez de un mensaje claro.
 *
 * Con este filtro, esa excepcion se atrapa antes de llegar al
 * navegador: se guarda un mensaje de error en sesion y se redirige
 * a la pagina anterior, sin necesidad de tocar cada servlet.
 *
 * No reemplaza una validacion especifica por campo (ese mensaje
 * seria mas generico que el de un try/catch hecho a mano dentro
 * del servlet), pero asegura que el sistema nunca se "rompa" de
 * forma visible ante un dato invalido.
 */
public class FiltroErroresServlet implements Filter {
    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(FiltroErroresServlet.class.getName());


    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request   = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        try {

            chain.doFilter(req, res);

        } catch (NumberFormatException e) {

            manejarError(request, response,
                    "Revisa los datos ingresados: algún campo numérico "
                    + "está vacío o tiene un valor inválido.");

        } catch (Exception e) {

            // Cualquier otra excepcion sin control tambien se atrapa
            // aqui para no mostrar la pantalla de error de Tomcat,
            // pero se imprime en consola para poder depurarla.
            LOG.log(java.util.logging.Level.SEVERE, "Error en FiltroErroresServlet", e);

            manejarError(request, response,
                    "Ocurrió un error al procesar la solicitud. "
                    + "Intenta nuevamente.");
        }
    }

    private void manejarError(HttpServletRequest request,
            HttpServletResponse response, String mensaje)
            throws IOException {

        HttpSession sesion = request.getSession();

        sesion.setAttribute("tipo", "error");
        sesion.setAttribute("mensaje", mensaje);

        // principal.jsp es la unica vista que NO lee "tipo"/"mensaje":
        // usa su propio par de nombres ("tipoAcceso"/"mensajeAcceso").
        // Se setean tambien estos para que el mensaje se vea sin
        // importar a cual de las dos paginas termine cayendo el redirect.
        sesion.setAttribute("tipoAcceso", "error");
        sesion.setAttribute("mensajeAcceso", mensaje);

        // Vuelve a la pagina desde donde se envio el formulario.
        // Si no hay referer disponible, cae al panel principal.
        String referer = request.getHeader("Referer");

        if (referer != null && !referer.isEmpty()) {
            response.sendRedirect(referer);
        } else {
            response.sendRedirect(
                    request.getContextPath() + "/principal.jsp");
        }
    }

    @Override
    public void destroy() {
    }
}