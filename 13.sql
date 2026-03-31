/*
13. Auditoría de rendimiento comercial por perfil organoléptico
Pregunta: ¿Cuál es el impacto financiero de los diferentes perfiles de sabor y cómo se distribuye la participación del ingreso neto entre ellos para identificar qué atributos sensoriales actúan como los principales dinamizadores de valor en la cartera de productos?
Salida: nombre_sabor, variedad_productos, total_ordenes, ingreso_neto_total, ticket_promedio_sabor, pct_participacion.
*/
WITH ventas_por_sabor AS
(
    SELECT nombre_sabor, order_id_nk, monto_neto, fv.producto_key
    FROM dm.fact_ventas fv
    INNER JOIN dm.producto_sabor ps ON fv.producto_key = ps.producto_key
    INNER JOIN dm.dim_sabores ds ON ps.sabor_key = ds.sabor_key
), saborer_consolidados AS
(
    SELECT nombre_sabor, COUNT(DISTINCT producto_key) variedad_productos, COUNT(DISTINCT order_id_nk) total_ordenes,
        SUM(monto_neto) ingreso_neto_total
    FROM ventas_por_sabor
    GROUP BY nombre_sabor
)
SELECT nombre_sabor, variedad_productos, total_ordenes, ROUND(ingreso_neto_total, 2) ingreso_neto_total,
	ROUND(ingreso_neto_total / NULLIF(total_ordenes, 0), 2) ticket_promedio_sabor,
    ROUND((ingreso_neto_total / SUM(ingreso_neto_total) OVER()) * 100, 2) pct_participacion
FROM saborer_consolidados
ORDER BY ingreso_neto_total DESC;
