<%@ page language="java"
contentType="text/html; charset=UTF-8"
pageEncoding="UTF-8"%>
<%@ page import="util.Html" %>

<!DOCTYPE html>
<html lang="es">
<head>
<meta name="viewport" content="width=device-width, initial-scale=1">

<meta charset="UTF-8">

<title>Minimarket - Login</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
rel="stylesheet">

<link rel="stylesheet"
href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

<style>

:root{
    --amarillo:#FFD200;
    --amarillo-hover:#E6BD00;
    --azul:#003DA5;
    --azul-hover:#002B7A;
    --azul-suave:#EEF3FB;
    --gris-texto:#5A6270;
}

body{
    min-height:100vh;
    padding:16px;
    display:flex;
    justify-content:center;
    align-items:center;
    font-family:'Inter','Segoe UI',system-ui,-apple-system,Roboto,sans-serif;

    /* Foto del minimarket + velo suave: la foto es clara y el velo azul
       tenue separa visualmente la tarjeta del fondo */
    background-color:#DDE6F5;
    background-image:
        linear-gradient(180deg, rgba(255,255,255,.10) 0%, rgba(0,43,122,.32) 100%),
        url('icons/fondo-login.jpg');
    background-size:cover;
    background-position:center;
    background-repeat:no-repeat;
    background-attachment:fixed;
}

.login-card{
    width:100%;
    max-width:430px;
    border:none;
    border-radius:24px;
    overflow:hidden;
    background:#FFFFFF;
    box-shadow:0 24px 60px rgba(0,30,90,.40), 0 0 0 1px rgba(255,255,255,.7);
    animation:entrada .5s ease both;
}

@keyframes entrada{
    from{ opacity:0; transform:translateY(14px); }
    to{ opacity:1; transform:none; }
}

@media (prefers-reduced-motion:reduce){
    .login-card{ animation:none; }
}

.login-header{
    background:var(--azul);
    color:#fff;
    text-align:center;
    padding:28px 24px 24px;
    border-bottom:5px solid var(--amarillo);
}

.logo{
    width:68px;
    height:68px;
    margin:0 auto;
    border-radius:18px;
    background:var(--amarillo);
    color:var(--azul);
    display:flex;
    align-items:center;
    justify-content:center;
    font-size:36px;
    box-shadow:0 6px 16px rgba(0,0,0,.25);
}

.login-header h2{
    color:#fff;
    letter-spacing:-.01em;
}

.login-header p{
    color:#D6E2FA;
    font-size:14px;
}

.login-body{
    padding:clamp(20px,6vw,34px);
}

.login-body .form-label{
    color:var(--azul);
}

.input-group-text{
    background:var(--azul-suave);
    color:var(--azul);
    border:1px solid #CBD5E6;
    border-right:none;
    font-size:18px;
}

.form-control{
    height:50px;
    border:1px solid #CBD5E6;
}

.form-control:focus{
    box-shadow:0 0 0 3px rgba(255,210,0,.35);
    border-color:var(--azul);
}

.btn-ver{
    background:var(--azul-suave);
    color:var(--azul);
    border:1px solid #CBD5E6;
    border-left:none;
    width:50px;
    font-size:18px;
}

.btn-ver:hover,
.btn-ver:focus-visible{
    background:#DCE6F7;
    color:var(--azul-hover);
}

.btn-login{
    background:var(--amarillo);
    color:var(--azul);
    border:none;
    height:50px;
    font-weight:700;
    letter-spacing:.01em;
    transition:background .2s ease-in-out, transform .1s ease;
}

.btn-login:hover{
    background:var(--amarillo-hover);
    color:var(--azul);
}

.btn-login:active{ transform:scale(.99); }

.btn-login:focus-visible{
    outline:3px solid rgba(0,61,165,.45);
    outline-offset:2px;
}

.footer-text{
    font-size:13px;
    color:var(--gris-texto);
}

.alert-danger,
.alert-warning{
    border-radius:10px;
    font-size:14px;
}


/* ===== Selector de apariencia (arriba a la derecha) ===== */
.selector-tema{
    position:fixed;
    top:14px;
    right:14px;
    z-index:20;
    display:flex;
    gap:4px;
    padding:5px;
    border-radius:14px;
    background:rgba(255,255,255,.88);
    box-shadow:0 4px 16px rgba(0,30,90,.25);
}

.selector-tema button{
    width:40px;
    height:40px;
    border:none;
    border-radius:10px;
    background:transparent;
    color:var(--azul);
    font-size:19px;
    display:flex;
    align-items:center;
    justify-content:center;
}

.selector-tema button:hover{ background:var(--azul-suave); }

.selector-tema button.active{
    background:var(--azul);
    color:#fff;
}

.selector-tema button:focus-visible{
    outline:3px solid rgba(0,61,165,.45);
    outline-offset:2px;
}

/* ===== Modo noche ===== */
[data-bs-theme="dark"] body{
    background-color:#0B1018;
    background-image:
        linear-gradient(180deg, rgba(0,0,0,.55) 0%, rgba(0,0,0,.78) 100%),
        url('icons/fondo-login.jpg');
}

[data-bs-theme="dark"] .login-card{
    background:#161D28;
    box-shadow:0 24px 60px rgba(0,0,0,.6), 0 0 0 1px rgba(255,255,255,.08);
}

[data-bs-theme="dark"] .login-body .form-label{ color:#8DB4FF; }

[data-bs-theme="dark"] .input-group-text,
[data-bs-theme="dark"] .btn-ver{
    background:#1C2636;
    color:#8DB4FF;
    border-color:#2B3544;
}

[data-bs-theme="dark"] .btn-ver:hover,
[data-bs-theme="dark"] .btn-ver:focus-visible{
    background:#243149;
    color:#CFE0FF;
}

[data-bs-theme="dark"] .form-control{
    background:#0F151E;
    color:#E6EAF0;
    border-color:#2B3544;
}

[data-bs-theme="dark"] .form-control::placeholder{ color:#7C889A; }

[data-bs-theme="dark"] .form-control:focus{
    border-color:#8DB4FF;
    box-shadow:0 0 0 3px rgba(255,210,0,.30);
}

[data-bs-theme="dark"] .footer-text{ color:#A9B4C4; }

[data-bs-theme="dark"] .alert-warning{
    background:#3A3110;
    color:#FFE08A;
}

[data-bs-theme="dark"] .selector-tema{
    background:rgba(22,29,40,.92);
    box-shadow:0 4px 16px rgba(0,0,0,.5);
}

[data-bs-theme="dark"] .selector-tema button{ color:#CFE0FF; }
[data-bs-theme="dark"] .selector-tema button:hover{ background:#243149; }
[data-bs-theme="dark"] .selector-tema button.active{ background:#3B6FD4; color:#fff; }

</style>

</head>

<body>
<main>

<div class="selector-tema" role="group" aria-label="Apariencia">
    <button type="button" data-tema-set="claro" aria-pressed="true"
            title="Modo día" aria-label="Modo día">
        <i class="bi bi-sun-fill"></i>
    </button>
    <button type="button" data-tema-set="oscuro" aria-pressed="false"
            title="Modo noche" aria-label="Modo noche">
        <i class="bi bi-moon-stars-fill"></i>
    </button>
    <button type="button" data-luz-toggle aria-pressed="false"
            title="Luz nocturna" aria-label="Luz nocturna">
        <i class="bi bi-sunset-fill"></i>
    </button>
</div>


<div class="card login-card">

    <div class="login-header">

        <div class="logo">
            <i class="bi bi-shop"></i>
        </div>

        <h1 class="fw-bold mt-3 mb-1 fs-2">
            Minimarket
        </h1>

        <p class="mb-0">
            Sistema de Gestión Comercial
        </p>

    </div>

    <div class="login-body">

        <form action="ServletLogin" method="post">

            <div class="mb-3">

                <label class="form-label fw-semibold" for="txtUsuario">

                    Usuario

                </label>

                <div class="input-group">

                    <span class="input-group-text">

                        <i class="bi bi-person-fill"></i>

                    </span>

                    <input
                        type="text"
                        id="txtUsuario"
                        name="txtUsuario"
                        class="form-control"
                        placeholder="Ingrese su usuario"
                        autocomplete="username"
                        autofocus
                        required>

                </div>

            </div>

            <div class="mb-4">

                <label class="form-label fw-semibold" for="txtClave">

                    Contraseña

                </label>

                <div class="input-group">

                    <span class="input-group-text">

                        <i class="bi bi-lock-fill"></i>

                    </span>

                    <input
                        type="password"
                        id="txtClave"
                        name="txtClave"
                        class="form-control"
                        placeholder="Ingrese su contraseña"
                        autocomplete="current-password"
                        required>

                    <button
                        type="button"
                        class="btn btn-ver"
                        id="btnVer"
                        aria-label="Mostrar u ocultar contraseña">

                        <i class="bi bi-eye-fill" id="iconoVer"></i>

                    </button>

                </div>

            </div>

            <button
                type="submit"
                class="btn btn-login w-100">

                <i class="bi bi-box-arrow-in-right me-2"></i>

                Ingresar al Sistema

            </button>

        </form>

        <%
        String error=request.getParameter("error");

        if(error!=null){
        %>

        <div class="alert alert-danger mt-4">

            <i class="bi bi-exclamation-triangle-fill me-2"></i>

            Usuario o contraseña incorrecta

        </div>

        <%
        }

        String bloqueado = request.getParameter("bloqueado");
        String minutos = request.getParameter("minutos");

        if (bloqueado != null) {
        %>

        <div class="alert alert-warning mt-4">

            <i class="bi bi-lock-fill me-2"></i>

            Demasiados intentos fallidos. Intenta nuevamente en <%=Html.escape(minutos)%> minuto(s).

        </div>

        <%
        }
        %>

        <div class="text-center mt-4 footer-text">

            © 2026 Minimarket - Control de Inventario

        </div>

    </div>

</div>
</main>

<script>
(function(){
    var btn = document.getElementById('btnVer');
    var inp = document.getElementById('txtClave');
    var ico = document.getElementById('iconoVer');

    btn.addEventListener('click', function(){
        var oculto = inp.type === 'password';
        inp.type = oculto ? 'text' : 'password';
        ico.className = oculto ? 'bi bi-eye-slash-fill' : 'bi bi-eye-fill';
        inp.focus();
    });
})();
</script>

<script src="js/tema.js?v=2"></script>

</body>
</html>
