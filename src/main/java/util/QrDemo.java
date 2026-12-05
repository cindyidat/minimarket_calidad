package util;

import java.util.Random;

/**
 * Genera un codigo QR FICTICIO solo para la representacion de prueba de la boleta.
 * No codifica datos reales ni es verificable por SUNAT.
 */
public final class QrDemo {

    private QrDemo() {
    }

    /** SVG de un QR de 25x25 modulos; el patron depende de la semilla (ej. el id de venta). */
    public static String svg(String semilla) {

        int n = 25;
        boolean[][] m = new boolean[n][n];
        Random r = new Random(semilla == null ? 0 : semilla.hashCode());

        for (int y = 0; y < n; y++) {
            for (int x = 0; x < n; x++) {
                m[y][x] = r.nextBoolean();
            }
        }

        // Tres marcadores de esquina, como en un QR real
        int[][] esquinas = { {0, 0}, {n - 7, 0}, {0, n - 7} };
        for (int[] e : esquinas) {
            for (int dy = 0; dy < 7; dy++) {
                for (int dx = 0; dx < 7; dx++) {
                    boolean borde = (dx == 0 || dx == 6 || dy == 0 || dy == 6);
                    boolean centro = (dx >= 2 && dx <= 4 && dy >= 2 && dy <= 4);
                    m[e[1] + dy][e[0] + dx] = borde || centro;
                }
            }
        }

        StringBuilder path = new StringBuilder();
        for (int y = 0; y < n; y++) {
            for (int x = 0; x < n; x++) {
                if (m[y][x]) {
                    path.append("M").append(x).append(' ').append(y).append("h1v1h-1z");
                }
            }
        }

        return "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + n + " " + n + "' "
                + "shape-rendering='crispEdges'>"
                + "<rect width='" + n + "' height='" + n + "' fill='#fff'/>"
                + "<path d='" + path + "' fill='#000'/>"
                + "</svg>";
    }
}
