<%@ page language="java" contentType="text/html; charset=ISO-8859-1"
pageEncoding="ISO-8859-1"%>

<%@page import="java.util.ArrayList"%>
<%@page import="bean.BeanRol"%>
<%@page import="mysql.Sql_Rol"%>

<%
Sql_Rol sqlRol = new Sql_Rol();
ArrayList<BeanRol> listaRoles = sqlRol.listarRoles();

request.setAttribute("paginaActiva", "usuarios");
request.setAttribute("tituloPagina", "Panel Administrativo");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">

<meta charset="ISO-8859-1">

<title>Registrar Trabajador</title>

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

                    <h2 class="mb-3">Registrar Trabajador</h2>
                    <hr>

                    <form action="ServletUsuarioAgregar" method="post">

                        <div class="row">

                            <div class="col-md-6 mb-3">
                                <label for="txtNombre">Nombre</label>
                                <input id="txtNombre" type="text"
                                       name="txtNombre"
                                       class="form-control"
                                       required>
                            </div>

                            <div class="col-md-6 mb-3">
                                <label for="txtDni">DNI</label>
                                <input id="txtDni" type="text"
                                       name="txtDni"
                                       class="form-control"
                                       maxlength="8"
                                       required>
                            </div>

                            <div class="col-md-6 mb-3">
                                <label for="txtUsuario">Usuario</label>
                                <input id="txtUsuario" type="text"
                                       name="txtUsuario"
                                       class="form-control"
                                       required>
                            </div>

                            <div class="col-md-6 mb-3">
                                <label for="txtClave">Clave</label>
                                <input id="txtClave" type="password"
                                       name="txtClave"
                                       class="form-control"
                                       required>
                            </div>

                            <div class="col-md-6 mb-3">
                                <label for="txtTelefono">Teléfono</label>
                                <input id="txtTelefono" type="text"
                                       name="txtTelefono"
                                       class="form-control">
                            </div>

                            <div class="col-md-6 mb-3">
                                <label for="txtCorreo">Correo</label>
                                <input id="txtCorreo" type="email"
                                       name="txtCorreo"
                                       class="form-control">
                            </div>

                            <div class="col-md-6 mb-3">
                                <label for="cmbRol">Rol</label>
                                <select id="cmbRol" name="cmbRol" class="form-select" required>
                                    <% for(BeanRol r : listaRoles){ %>
                                        <option value="<%=r.getIdRol()%>">
                                            <%=r.getNombreRol()%>
                                        </option>
                                    <% } %>
                                </select>
                            </div>

                            <div class="col-md-6 mb-3">
                                <label for="cmbEstado">Estado</label>
                                <select id="cmbEstado" name="cmbEstado" class="form-select">
                                    <option value="ACTIVO">ACTIVO</option>
                                    <option value="INACTIVO">INACTIVO</option>
                                </select>
                            </div>

                        </div>

                        <button type="submit"
                                class="btn btn-success">
                            Guardar
                        </button>

                        <a href="bandejaUsuario.jsp"
                           class="btn btn-secondary">
                            Volver
                        </a>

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