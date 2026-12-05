package util;

import java.math.BigDecimal;
import java.math.RoundingMode;

/**
 * Convierte un monto en soles a letras, como se imprime en los comprobantes.
 * Ejemplo: 442.50 -> "CUATROCIENTOS CUARENTA Y DOS CON 50/100 SOLES"
 */
public class NumeroALetras {

    private static final String[] BASE = {
        "cero", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve",
        "diez", "once", "doce", "trece", "catorce", "quince", "dieciséis", "diecisiete",
        "dieciocho", "diecinueve", "veinte", "veintiuno", "veintidós", "veintitrés",
        "veinticuatro", "veinticinco", "veintiséis", "veintisiete", "veintiocho", "veintinueve"
    };

    private static final String[] DECENAS = {
        "", "", "", "treinta", "cuarenta", "cincuenta", "sesenta", "setenta", "ochenta", "noventa"
    };

    private static final String[] CENTENAS = {
        "", "ciento", "doscientos", "trescientos", "cuatrocientos", "quinientos",
        "seiscientos", "setecientos", "ochocientos", "novecientos"
    };

    public static String convertir(double monto) {

        BigDecimal bd = BigDecimal.valueOf(monto).setScale(2, RoundingMode.HALF_UP);
        long entero = bd.longValue();
        int centimos = bd.remainder(BigDecimal.ONE).movePointRight(2).intValue();

        return (letras(entero) + " con " + String.format("%02d", centimos) + "/100 soles")
                .toUpperCase();
    }

    private static String letras(long n) {

        if (n < 30) {
            return BASE[(int) n];
        }
        if (n < 100) {
            int d = (int) (n / 10);
            int u = (int) (n % 10);
            return DECENAS[d] + (u > 0 ? " y " + BASE[u] : "");
        }
        if (n == 100) {
            return "cien";
        }
        if (n < 1000) {
            int c = (int) (n / 100);
            long resto = n % 100;
            return CENTENAS[c] + (resto > 0 ? " " + letras(resto) : "");
        }
        if (n < 1000000) {
            long miles = n / 1000;
            long resto = n % 1000;
            String parte = (miles == 1) ? "mil" : apocope(letras(miles)) + " mil";
            return parte + (resto > 0 ? " " + letras(resto) : "");
        }
        long millones = n / 1000000;
        long resto = n % 1000000;
        String parte = (millones == 1) ? "un millón" : apocope(letras(millones)) + " millones";
        return parte + (resto > 0 ? " " + letras(resto) : "");
    }

    /** "uno" -> "un" y "veintiuno" -> "veintiún" cuando va antes de mil o millones. */
    private static String apocope(String texto) {
        if (texto.endsWith("veintiuno")) {
            return texto.substring(0, texto.length() - 9) + "veintiún";
        }
        if (texto.endsWith("uno")) {
            return texto.substring(0, texto.length() - 3) + "un";
        }
        return texto;
    }

    private NumeroALetras() {
    }
}
