/*
8. Análisis de ciclicidad semanal y concentración del valor transaccional
Pregunta: ¿Cómo se distribuye la densidad del ingreso neto a lo largo de los días de la semana y cuál es el peso relativo (participación porcentual) de cada jornada en la generación de valor total de la compañía, identificando mediante un ranking de importancia los días críticos para la operación financiera frente a la cantidad de órdenes procesadas?
Salida: nombre_dia, total_ordenes, ingreso_neto_total, participacion_porcentual, ranking_importancia.
*/
WITH ventas_por_dia AS
(
    SELECT dia_semana, nombre_dia, SUM(monto_neto) ingreso_neto_total, COUNT(DISTINCT order_id_nk) total_ordenes
    FROM dm.dim_tiempo dt
    INNER JOIN dm.fact_ventas fv ON dt.tiempo_key = fv.tiempo_orden_key
    GROUP BY dia_semana, nombre_dia
)
SELECT nombre_dia, total_ordenes, ROUND(ingreso_neto_total, 2) ingreso_neto_total,
	ROUND((ingreso_neto_total / SUM(ingreso_neto_total) OVER()) * 100, 2) participacion_porcentual,
    DENSE_RANK() OVER(ORDER BY ingreso_neto_total DESC) ranking_importancia
FROM ventas_por_dia
ORDER BY dia_semana;
