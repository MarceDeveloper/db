/*
12. Análisis de afinidad de productos y sinergia transaccional (cross-selling)
Pregunta: ¿Cuáles son las duplas de productos con mayor frecuencia de co-ocurrencia dentro de una misma orden y cuál es el valor económico conjunto que generan, para diseñar estrategias de empaquetamiento y optimización de reglas de asociación en el motor de recomendaciones?
Salida: producto_a, producto_b, frecuencia_coocurrencia, ingreso_total_combinado, ranking_afinidad.
*/
WITH pares_productos AS
(
    SELECT f1.order_id_nk, p1.product_name producto_A, p2.product_name producto_B,
        f1.monto_neto + f2.monto_neto ingreso_neto_dupla
    FROM dm.fact_ventas f1
    INNER JOIN dm.fact_ventas f2 ON f1.order_id_nk = f2.order_id_nk AND f1.producto_key < f2.producto_key
    INNER JOIN dm.dim_producto p1 ON f1.producto_key = p1.producto_key
    INNER JOIN dm.dim_producto p2 ON f2.producto_key = p2.producto_key
), afinidad AS
(
    SELECT producto_A, producto_B, COUNT(*) frecuencia_coocurrencia, SUM(ingreso_neto_dupla) ingreso_total_combinado,
        AVG(ingreso_neto_dupla) ticket_promedio_dupla
    FROM pares_productos
    GROUP BY producto_A, producto_B
)
SELECT producto_A, producto_B, frecuencia_coocurrencia, ROUND(ingreso_total_combinado, 2) ingreso_total_combinado,
    DENSE_RANK() OVER (ORDER BY frecuencia_coocurrencia DESC) ranking_afinidad
FROM afinidad
WHERE frecuencia_coocurrencia > 1
ORDER BY frecuencia_coocurrencia DESC, ingreso_total_combinado DESC
LIMIT 20;
