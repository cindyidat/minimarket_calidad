<%@ page language="java" contentType="text/html; charset=ISO-8859-1"
pageEncoding="ISO-8859-1"%>

<%@page import="java.util.ArrayList"%>
<%@page import="bean.BeanUsuario"%>
<%@page import="bean.BeanRol"%>
<%@page import="mysql.Sql_Usuario"%>
<%@page import="mysql.Sql_Rol"%>

<%
int id =
Integer.parseInt(
request.getParameter("id"));

Sql_Usuario sql =
new Sql_Usuario();

BeanUsuario u =
sql.buscarUsuario(id);

Sql_Rol sqlRol = new Sql_Rol();
ArrayList<BeanRol> listaRoles = sqlRol.listarRoles();

request.setAttribute("paginaActiva", "usuarios");
request.setAttribute("tituloPagina", "Editar Trabajador");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
<meta charset="ISO-8859-1">
<title>Editar Trabajador</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<link href="css/estilo.css" rel="stylesheet">
</head>

<body>

<div class="container-fluid">
    <div class="row">

        <%@ include file="header.jsp" %>

            <div class="card card-resumen">
                <div class="card-body">

                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h4 class="mb-0">Editar Trabajador</h4>
                    </div>

                    <hr>

                    <form action="ServletUsuarioActualizar" method="post">

                        <input type="hidden" name="txtId" value="<%=u.getIdUsuario()%>">

                        <div class="row">

                            <div class="col-md-6 mb-3">
                                <label class="form-label" for="txtNombre">Nombre</label>
                                <input id="txtNombre" type="text" name="txtNombre"
                                       value="<%=u.getNombre()%>"
                                       class="form-control"
                                       required>
                            </div>

                            <div class="col-md-6 mb-3">
                                <label class="form-label" for="txtDni">DNI</label>
                                <input id="txtDni" type="text" name="txtDni"
                                       value="<%=u.getDni()%>"
                                       class="form-control"
                                       maxlength="8"
                                       required>
                            </div>

                            <div class="col-md-6 mb-3">
                                <label class="form-label" for="txtUsuario">Usuario</label>
                                <input id="txtUsuario" type="text" name="txtUsuario"
                                       value="<%=u.getUsuario()%>"
                                       class="form-control"
                                       required>
                            </div>

                            <div class="col-md-6 mb-3">
                                <label class="form-label" for="txtClave">Nueva Contraseña <small class="text-muted">(dejar vacio para no cambiar)</small></label>
                                <input id="txtClave" type="password" name="txtClave"
                                       class="form-control"
                                       placeholder="Nueva contraseña">
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label" for="txtTelefono">Teléfono</label>
                                <input id="txtTelefono" type="text" name="txtTelefono"
                                       value="<%=u.getTelefono()%>"
                                       class="form-control">
                            </div>

                            <div class="col-md-6 mb-3">
                                <label class="form-label" for="txtCorreo">Correo</label>
                                <input id="txtCorreo" type="email" name="txtCorreo"
                                       value="<%=u.getCorreo()%>"
                                       class="form-control">
                            </div>

                            <div class="col-md-6 mb-3">
                                <label class="form-label" for="cmbRol">Rol</label>
                                <select id="cmbRol" name="cmbRol" class="form-select" required>
                                    <% for(BeanRol r : listaRoles){ %>
                                        <option value="<%=r.getIdRol()%>"
                                        <%= (r.getIdRol() == u.getIdRol()) ? "selected" : "" %>>
                                            <%=r.getNombreRol()%>
                                        </option>
                                    <% } %>
                                </select>
                            </div>

                            <div class="col-md-6 mb-3">
                                <label class="form-label" for="cmbEstado">Estado</label>
                                <select id="cmbEstado" name="cmbEstado" class="form-select">
                                    <option value="ACTIVO"
                                    <%= u.getEstado().equals("ACTIVO") ? "selected" : "" %>>
                                    ACTIVO
                                    </option>
                                    <option value="INACTIVO"
                                    <%= u.getEstado().equals("INACTIVO") ? "selected" : "" %>>
                                    INACTIVO
                                    </option>
                                </select>
                            </div>

                        </div>

                        <button type="submit" class="btn btn-warning">Actualizar</button>
                        <a href="bandejaUsuario.jsp" class="btn btn-secondary">Volver</a>

                    </form>

                </div>
            </div>

        </div><!-- cierra col-md-10 abierto por header.jsp -->
    </div>

<%
String tipo = (String) session.getAttribute("tipo");
String mensaje = (String) session.getAttribute("mensaje");

if (mensaje != null) {
    String mensajeJs = mensaje
            .replace("\\", "\\\\")
            .replace("\"", "\\\"")
            .replace("\n", " ");
%>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<script>
Swal.fire({
    icon: "<%=tipo%>",
    title: "Sistema",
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