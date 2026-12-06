# Sistema Minimarket (Java Servlets + JSP + MySQL)

Proyecto listo para abrir y ejecutar en **Visual Studio Code**. No necesitas Eclipse ni instalar Tomcat: Maven lo descarga y lo levanta solo.

## Requisitos (una sola vez)
1. **JDK 21** instalado (`java -version` debe mostrar 21).
2. **VS Code** con la extensión **Extension Pack for Java** (VS Code te la sugiere al abrir la carpeta).
3. **MySQL o MariaDB** corriendo en `localhost:3306` (por ejemplo, XAMPP).
4. Conexión a internet la primera vez (se descargan Maven, las librerías y Tomcat).

No hace falta instalar Maven: el proyecto incluye `mvnw` (Maven Wrapper).

## 1. Crear la base de datos (una sola vez)
Crea una base llamada `bd_minimarket` e importa `database/bd_minimarket.sql`.

- **phpMyAdmin:** Nueva > nombre `bd_minimarket` (cotejamiento `utf8mb4_general_ci`) > pestaña Importar > elegir `database/bd_minimarket.sql`.
- **Consola:**
  ```
  mysql -u root -e "CREATE DATABASE bd_minimarket CHARACTER SET utf8mb4"
  mysql -u root bd_minimarket < database/bd_minimarket.sql
  mysql -u root bd_minimarket < database/agregar_referencia_pago.sql
  ```

**Importante:** después de `bd_minimarket.sql` hay que ejecutar también `database/agregar_referencia_pago.sql`. Ese script agrega la columna `referenciaPago` (tarjeta, Yape o Plin) que usa el registro de ventas. Sin ese paso, las ventas fallan.

No hace falta `database/actualizar_comprobantes.sql` en una instalación nueva, porque `bd_minimarket.sql` ya incluye esos cambios. Ese script es solo para actualizar una base anterior.

## 2. Ejecutar
Abre la carpeta del proyecto en VS Code y elige una opción:

- **Menú:** Terminal > Ejecutar tarea de compilación (Ctrl+Shift+B) > "Ejecutar Minimarket (Tomcat)".
- **Terminal** (Windows): `.\mvnw.cmd package cargo:run`
- **Terminal** (Mac/Linux): `./mvnw package cargo:run`

Cuando aparezca `Press Ctrl-C to stop the container...`, abre en el navegador:

**http://localhost:8080/minimarket/login.jsp**

Para detenerlo: Ctrl+C en la terminal.

## Usuario y contraseña de MySQL
Por defecto usa `root` sin contraseña (igual que antes). Si el tuyo es distinto, no edites el código: define variables de entorno antes de ejecutar.

Windows (PowerShell):
```
$env:DB_USER="root"; $env:DB_PASS="tu_clave"; .\mvnw.cmd package cargo:run
```
Mac/Linux:
```
DB_USER=root DB_PASS=tu_clave ./mvnw package cargo:run
```
También puedes cambiar el host/puerto/base con `DB_URL` (ej. `jdbc:mysql://localhost:3306/bd_minimarket?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC`).

## Problemas comunes
- **Puerto 8080 ocupado:** cierra lo que lo use o cambia `cargo.servlet.port` en `pom.xml`.
- **"Communications link failure" / no conecta a la BD:** verifica que MySQL esté encendido y que la base `bd_minimarket` exista.
- **`java -version` no es 21:** instala JDK 21 y apunta `JAVA_HOME` a él.
- **Error de descarga de Tomcat:** revisa tu internet; se baja de archive.apache.org.

## Estructura
```
pom.xml                  dependencias y ejecución con Tomcat (Maven)
database/                script SQL de la base de datos
src/main/java/           servlets, beans, filtros, acceso a datos (MySQL)
src/main/webapp/         JSP, CSS, JS, iconos
.vscode/                 tareas y extensiones recomendadas
mvnw, mvnw.cmd           Maven Wrapper (no requiere instalar Maven)
```
