package servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;

import bean.BeanLote;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import mysql.Sql_Lote;

@WebServlet("/ServletLotesPorProducto")
public class ServletLotesPorProducto extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        int idProducto = Integer.parseInt(request.getParameter("idProducto"));

        Sql_Lote sqlLote = new Sql_Lote();
        ArrayList<BeanLote> lista = sqlLote.listarLotesPorProducto(idProducto);

        StringBuilder json = new StringBuilder();
        json.append("[");

        for (int i = 0; i < lista.size(); i++) {

            BeanLote l = lista.get(i);

            if (i > 0) {
                json.append(",");
            }

            json.append("{");
            json.append("\"idLote\":").append(l.getIdLote()).append(",");
            json.append("\"cantidad\":").append(l.getCantidad()).append(",");
            json.append("\"fechaIngreso\":\"").append(l.getFechaIngreso()).append("\",");
            json.append("\"fechaVencimiento\":\"").append(l.getFechaVencimiento()).append("\"");
            json.append("}");
        }

        json.append("]");

        PrintWriter out = response.getWriter();
        out.print(json.toString());
        out.flush();
    }
}
