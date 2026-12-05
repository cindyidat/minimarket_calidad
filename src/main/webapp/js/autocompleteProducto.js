/**
 * Autocompletado de productos reutilizable.
 *
 * Uso en el JSP:
 *
 *   <input type="text" id="buscarProducto" class="form-control"
 *          placeholder="Escribe el nombre del producto...">
 *   <input type="hidden" id="idProductoSeleccionado" name="cmbProducto">
 *   <div id="sugerenciasProducto" class="list-group"
 *        style="position:absolute; z-index:1000;"></div>
 *
 *   <script src="js/autocompleteProducto.js"></script>
 *   <script>
 *       initAutocompleteProducto({
 *           inputId: "buscarProducto",
 *           hiddenId: "idProductoSeleccionado",
 *           sugerenciasId: "sugerenciasProducto"
 *       });
 *   </script>
 */

function initAutocompleteProducto(config) {

    var input = document.getElementById(config.inputId);
    var hidden = document.getElementById(config.hiddenId);
    var caja = document.getElementById(config.sugerenciasId);

    var timeoutId = null;

    input.addEventListener("input", function () {

        var texto = input.value.trim();

        // Si el usuario sigue escribiendo, ya no hay un producto
        // valido seleccionado todavia
        hidden.value = "";

        if (timeoutId) {
            clearTimeout(timeoutId);
        }

        if (texto.length < 2) {
            caja.innerHTML = "";
            caja.style.display = "none";
            return;
        }

        // Espera 300ms despues de la ultima tecla antes de buscar,
        // para no saturar al servidor con una peticion por cada letra
        timeoutId = setTimeout(function () {
            buscarProductos(texto, caja, input, hidden, config);
        }, 300);
    });

    // Cierra las sugerencias si el usuario hace clic fuera
    document.addEventListener("click", function (e) {
        if (e.target !== input) {
            caja.style.display = "none";
        }
    });
}

function buscarProductos(texto, caja, input, hidden, config) {

    fetch("ServletBuscarProducto?texto=" + encodeURIComponent(texto))
        .then(function (resp) {
            return resp.json();
        })
        .then(function (productos) {

            caja.innerHTML = "";

            if (productos.length === 0) {
                caja.innerHTML =
                    '<div class="list-group-item text-muted">' +
                    "Sin resultados" +
                    "</div>";
                caja.style.display = "block";
                return;
            }

            productos.forEach(function (p) {

                var item = document.createElement("button");
                item.type = "button";
                item.className = "list-group-item list-group-item-action";
                item.textContent =
                    p.nombre + " (Stock: " + p.stock + ")";

                item.addEventListener("click", function () {
                    input.value = p.nombre;
                    hidden.value = p.id;
                    // Guarda stock y precio en data-* del hidden, por si
                    // la pantalla que usa este autocomplete los necesita
                    // (ej. ajusteInventario.jsp) sin pedirlos otra vez al servidor
                    hidden.setAttribute("data-stock", p.stock);
                    hidden.setAttribute("data-precio", p.precioVenta);
                    caja.innerHTML = "";
                    caja.style.display = "none";

                    // Si la pantalla definio un callback onSeleccionar,
                    // lo dispara pasandole el producto completo
                    if (typeof config.onSeleccionar === "function") {
                        config.onSeleccionar(p);
                    }
                });

                caja.appendChild(item);
            });

            caja.style.display = "block";
        })
        .catch(function (err) {
            console.error("Error buscando productos:", err);
        });
}