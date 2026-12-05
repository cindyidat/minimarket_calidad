package servlet;

import java.io.IOException;

import bean.BeanAjusteInventario;
import bean.BeanLote;
import bean.BeanUsuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import mysql.Sql_AjusteInventario;
import mysql.Sql_Lote;
import util.Auditoria;

@WebServlet("/ServletAjusteInventario")
public class ServletAjusteInventario extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession(false);

        // ── 1. Verificar PIN del supervisor ──────────────────────────────────
        Object supervisorAut = sesion.getAttribute("supervisorAutorizoAccion");

        if (supervisorAut == null) {
            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje",
                "El ajuste manual de inventario requiere autorizacion " +
                "del Jefe de Inventario o Administrador mediante su PIN.");
            response.sendRedirect("ajusteInventario.jsp");
            return;
        }

        sesion.removeAttribute("supervisorAutorizoAccion");

        // ── 2. Leer parametros del formulario ────────────────────────────────
        int    idLote      = Integer.parseInt(request.getParameter("idLote"));
        int    stockFisico = Integer.parseInt(request.getParameter("stockFisico"));
        String motivo      = request.getParameter("motivo");

        // ── 3. Obtener el lote real desde la BD (no se confia en el cliente) ──
        Sql_Lote sqlLote = new Sql_Lote();
        BeanLote lote = sqlLote.buscarLote(idLote);

        if (lote == null) {
            sesion.setAttribute("tipo", "error");
            sesion.setAttribute("mensaje", "Lote no encontrado.");
            response.sendRedirect("ajusteInventario.jsp");
            return;
        }

        int stockSistema = lote.getCantidad();
        int diferencia   = stockFisico - stockSistema;

        // ── 4. Armar el bean ─────────────────────────────────────────────────
        BeanUsuario usuario = (BeanUsuario) sesion.getAttribute("usuario");

        BeanAjusteInventario ajuste = new BeanAjusteInventario();
        ajuste.setIdLote         (idLote);
        ajuste.setIdProducto     (lote.getIdProducto());
        ajuste.setStockSistema   (stockSistema);
        ajuste.setStockFisico    (stockFisico);
        ajuste.setDiferencia     (diferencia);
        ajuste.setMotivo         (motivo);
        ajuste.setSupervisorAut  (supervisorAut.toString());
        ajuste.setUsuarioRegistra(usuario.getUsuario());

        // ── 5. Persistir: historial + correccion de lote + correccion de stock total
        new Sql_AjusteInventario().registrarAjuste(ajuste);

        // ── 6. Auditoria ─────────────────────────────────────────────────────
        String resumen = String.format(
            "Ajuste inventario: %s (Lote #%d) | Sistema=%d | Fisico=%d | Diferencia=%d | Motivo: %s | Autorizado: %s",
            lote.getNombreProducto(), idLote,
            stockSistema, stockFisico, diferencia,
            motivo, supervisorAut
        );
        Auditoria.registrar(sesion, resumen);

        // ── 7. Mensaje flash ─────────────────────────────────────────────────
        String signo = diferencia > 0 ? "+" : "";
        sesion.setAttribute("tipo", "success");
        sesion.setAttribute("mensaje",
            "Ajuste registrado. Lote #" + idLote + " de \"" + lote.getNombreProducto() +
            "\" actualizado de " + stockSistema +
            " a " + stockFisico +
            " unidades (diferencia: " + signo + diferencia + ")." +
            " Autorizado por: " + supervisorAut + ".");

        response.sendRedirect("ajusteInventario.jsp");
    }
}