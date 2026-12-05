package util;

import java.util.concurrent.ConcurrentHashMap;

/**
 * Control simple de intentos fallidos de login, para frenar ataques
 * de fuerza bruta (probar muchas contraseñas seguidas contra el
 * mismo usuario).
 *
 * Se guarda en memoria del servidor (no en la base de datos ni en
 * la sesion del navegador), porque cuando alguien falla el login
 * todavia no tiene una sesion "de usuario" creada. El contador es
 * por nombre de usuario: despues de MAX_INTENTOS fallos seguidos,
 * ese usuario queda bloqueado por BLOQUEO_MINUTOS minutos, sin
 * importar desde que navegador o IP se intente.
 *
 * Nota: al reiniciar Tomcat, los contadores se reinician (es
 * memoria, no persiste). Para un proyecto academico esto es
 * aceptable; en un sistema en produccion se guardaria en la BD
 * o en un cache compartido (Redis, etc.) si hay varios servidores.
 */
public class LoginIntentos {

    private static final int MAX_INTENTOS = 5;
    private static final long BLOQUEO_MINUTOS = 3;

    private static class Registro {
        int intentosFallidos = 0;
        long bloqueadoHastaMillis = 0;
    }

    private static final ConcurrentHashMap<String, Registro> registros =
            new ConcurrentHashMap<>();

    /**
     * True si este usuario esta bloqueado en este momento por
     * demasiados intentos fallidos recientes.
     */
    public static boolean estaBloqueado(String usuario) {

        if (usuario == null) {
            return false;
        }

        Registro r = registros.get(usuario.trim().toLowerCase());

        if (r == null) {
            return false;
        }

        return System.currentTimeMillis() < r.bloqueadoHastaMillis;
    }

    /**
     * Minutos restantes de bloqueo (redondeado hacia arriba).
     * Devuelve 0 si no esta bloqueado.
     */
    public static long minutosRestantes(String usuario) {

        if (usuario == null) {
            return 0;
        }

        Registro r = registros.get(usuario.trim().toLowerCase());

        if (r == null) {
            return 0;
        }

        long restanteMillis = r.bloqueadoHastaMillis - System.currentTimeMillis();

        if (restanteMillis <= 0) {
            return 0;
        }

        return (restanteMillis / 60000) + 1;
    }

    /**
     * Registra un intento fallido. Si llega al maximo, activa el
     * bloqueo temporal.
     */
    public static void registrarFallo(String usuario) {

        if (usuario == null || usuario.trim().isEmpty()) {
            return;
        }

        String clave = usuario.trim().toLowerCase();

        Registro r = registros.computeIfAbsent(clave, k -> new Registro());

        r.intentosFallidos++;

        if (r.intentosFallidos >= MAX_INTENTOS) {
            r.bloqueadoHastaMillis =
                    System.currentTimeMillis() + (BLOQUEO_MINUTOS * 60000);
        }
    }

    /**
     * Limpia el contador de un usuario (llamar tras un login exitoso).
     */
    public static void registrarExito(String usuario) {

        if (usuario == null) {
            return;
        }

        registros.remove(usuario.trim().toLowerCase());
    }
}