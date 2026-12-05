/*
 * Apariencia del sistema: modo dia (claro), modo noche (oscuro)
 * y "luz nocturna" (tinte calido que reduce la luz azul).
 *
 * - El modo (claro/oscuro) y la luz nocturna son independientes:
 *   se puede usar luz nocturna sobre el modo claro o sobre el oscuro.
 * - La eleccion se guarda en el navegador (localStorage) y se mantiene
 *   al cambiar de pantalla y al volver a abrir el sistema.
 * - Los botones se identifican con atributos:
 *     data-tema-set="claro|oscuro"   -> elige el modo
 *     data-luz-toggle                -> enciende/apaga la luz nocturna
 *     data-tema-icono                -> icono que refleja el modo actual
 *     data-luz-estado                -> texto "Activada"/"Desactivada"
 */
(function () {
    'use strict';

    var K_TEMA = 'mm_tema';
    var K_LUZ  = 'mm_luz';
    var root   = document.documentElement;

    function leer(clave) {
        try { return window.localStorage.getItem(clave); } catch (e) { return null; }
    }

    function guardar(clave, valor) {
        try { window.localStorage.setItem(clave, valor); } catch (e) { /* sin almacenamiento */ }
    }

    // El comprobante se imprime: siempre se muestra en claro.
    var forzarClaro = /comprobante\.jsp/i.test(window.location.pathname);

    // Capa de luz nocturna (tinte calido sobre toda la pantalla).
    // No bloquea clics y no se imprime.
    var estilo = document.createElement('style');
    estilo.textContent =
        'html[data-luz="1"]::after{' +
            'content:"";position:fixed;top:0;left:0;right:0;bottom:0;' +
            'pointer-events:none;z-index:2147483647;' +
            'background:rgba(255,150,40,.24);mix-blend-mode:multiply;}' +
        '@media print{html[data-luz="1"]::after{display:none;}}';
    (document.head || root).appendChild(estilo);

    function modoActual() {
        return leer(K_TEMA) === 'oscuro' ? 'oscuro' : 'claro';
    }

    function luzActiva() {
        return leer(K_LUZ) === '1';
    }

    function actualizarInterfaz(modo, luz) {
        var i, lista;

        lista = document.querySelectorAll('[data-tema-set]');
        for (i = 0; i < lista.length; i++) {
            var activo = lista[i].getAttribute('data-tema-set') === modo;
            lista[i].classList.toggle('active', activo);
            lista[i].setAttribute('aria-pressed', activo ? 'true' : 'false');
        }

        lista = document.querySelectorAll('[data-luz-toggle]');
        for (i = 0; i < lista.length; i++) {
            lista[i].classList.toggle('active', luz);
            lista[i].setAttribute('aria-pressed', luz ? 'true' : 'false');
        }

        lista = document.querySelectorAll('[data-luz-estado]');
        for (i = 0; i < lista.length; i++) {
            lista[i].textContent = luz ? 'Activada' : 'Desactivada';
        }

        lista = document.querySelectorAll('[data-tema-icono]');
        for (i = 0; i < lista.length; i++) {
            lista[i].className = 'bi ' + (modo === 'oscuro' ? 'bi-moon-stars-fill' : 'bi-sun-fill');
        }
    }

    function aplicar() {
        var modo = modoActual();
        var luz  = luzActiva();
        var efectivo = forzarClaro ? 'claro' : modo;

        root.setAttribute('data-bs-theme', efectivo === 'oscuro' ? 'dark' : 'light');
        root.setAttribute('data-tema', efectivo);
        root.setAttribute('data-luz', luz ? '1' : '0');

        actualizarInterfaz(modo, luz);
    }

    document.addEventListener('click', function (e) {
        var destino = e.target;
        if (!destino || !destino.closest) { return; }

        var botonTema = destino.closest('[data-tema-set]');
        if (botonTema) {
            guardar(K_TEMA, botonTema.getAttribute('data-tema-set'));
            aplicar();
            return;
        }

        var botonLuz = destino.closest('[data-luz-toggle]');
        if (botonLuz) {
            guardar(K_LUZ, luzActiva() ? '0' : '1');
            aplicar();
        }
    });

    // Si se cambia la apariencia en otra pestana, esta se actualiza sola.
    window.addEventListener('storage', function (e) {
        if (e.key === K_TEMA || e.key === K_LUZ) { aplicar(); }
    });

    // Se aplica de inmediato (evita el parpadeo) y de nuevo al cargar la
    // pagina para marcar los botones.
    aplicar();
    document.addEventListener('DOMContentLoaded', aplicar);
})();
