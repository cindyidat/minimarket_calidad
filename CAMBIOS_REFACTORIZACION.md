# Refactorización CU06 Registrar venta (semana 12)

Esta carpeta es la versión **refactorizada**. Tu zip original es el "antes".
Cada archivo modificado tiene arriba un comentario **CÓDIGO REFACTORIZADO** con el motivo y los cambios.
Para encontrarlos todos en VS Code: `Ctrl+Shift+F` y busca `CÓDIGO REFACTORIZADO`.

Regla: solo cambió la **estructura** del código; el comportamiento es el mismo (mismas reglas, mensajes y redondeos).

Las rutas empiezan en `src/main/java/`.

---

## 1. `servlet/ServletConfirmarVenta.java` (modificado)

El método `doPost` pasó de 222 a 134 líneas.

| Qué | ANTES (líneas) | DESPUÉS (líneas) |
|---|---|---|
| Validación de boleta/factura (DNI, RUC, razón social) | 65–117 | 90–115 (ahora llama a `ValidadorComprobante`) |
| Cálculo de IGV, total y vuelto | 119–144 | 117–130 (ahora llama a `CalculadoraVenta`) |
| Detalle + descuento de stock + FEFO | 171–209 | 159–163 y método `registrarDetalleYDescontarStock` (línea 200) |
| Mensaje de resultado (éxito / stock bajo) | 228–246 | 181–183 y método `guardarMensajeResultado` (línea 248) |
| Método privado `limpiar()` | 255 | movido a `ValidadorComprobante` |

## 2. `util/CalculadoraVenta.java` (clase NUEVA)

Calcula op. gravada, op. exonerada, IGV (18%), total y vuelto. No depende de servlets ni de la base de datos. Los textos "GRAVADO" y "EFECTIVO" y el 0.18 pasaron a constantes.

## 3. `util/ValidadorComprobante.java` (clase NUEVA)

Valida los datos de la boleta o factura y devuelve un resultado con los datos normalizados y el mensaje de error, si lo hay. "FACTURA" y "BOLETA" pasaron a constantes.

## 4. `mysql/Sql_Venta.java` (modificado: solo `registrarVentaRetornandoId`)

| Qué | ANTES | DESPUÉS |
|---|---|---|
| Método de ~115 líneas con 3 consultas y el INSERT | 25–139 | 48–88 (solo coordina la transacción) |
| Siguiente número del correlativo | dentro del método largo | método `obtenerSiguienteNumero` (línea 94) |
| Serie del comprobante | dentro del método largo | método `obtenerSerie` (línea 126) |
| INSERT de la venta | dentro del método largo | método `insertarVenta` (línea 150) |

Mismas consultas SQL y misma transacción única (commit / rollback). Los `PreparedStatement` y `ResultSet` ahora se cierran con try-with-resources.

## 5. `servlet/ServletAgregarDetalle.java` (modificado)

| Qué | ANTES | DESPUÉS |
|---|---|---|
| For que suma lo que ya hay en el carrito | 84–90 | método `cantidadEnCarrito` (línea 135) |
| Texto del mensaje "Stock insuficiente" | 98–105 | método `mensajeStockInsuficiente` (línea 153) |

## 6. `BeanProducto.java` en la raíz de `src/main/java/` (ELIMINADO)

Clase vacía en el paquete por defecto. Nadie la usaba: todos los archivos importan `bean.BeanProducto`.

---

## Cómo se comprobó

- Compila (los archivos modificados, con las librerías de Tomcat).
- Se comparó la lógica nueva contra la original (copiada tal cual del servlet de antes):
  2160 combinaciones de datos de boleta/factura y 20000 ventas aleatorias (IGV, total, vuelto): **0 diferencias**.
- **No se ejecutó** el flujo completo (Tomcat + MySQL). Eso se verifica con tus casos Selenium antes y después.

## Qué NO se tocó (queda para otra versión)

Estos comportamientos se conservaron a propósito, porque refactorizar no cambia lo que hace el programa:

1. Si el monto entregado es menor al total, el vuelto queda en 0 y la venta se confirma.
2. `Double.parseDouble` del monto entregado sin control: un valor no numérico da error.
3. Detalle, stock y lotes se guardan fuera de la transacción de la venta.
4. Los importes siguen usando `double` (a futuro, `BigDecimal`).
