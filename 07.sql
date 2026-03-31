/*
7. Análisis de ciclicidad comercial y comportamiento estacional de la demanda
Pregunta: ¿Cómo fluctúa la actividad comercial de la empresa a lo largo del ciclo anual, identificando no solo los picos máximos y mínimos de facturación, sino también la tendencia suavizada (media móvil) para distinguir variaciones estacionales de anomalías puntuales, y cuál es el peso porcentual específico de cada mes dentro de su respectivo trimestre?
Salida: trimestre, nombre_mes, total_ordenes, ingreso_neto, media_movil_3_meses, pct_trimestre, etiqueta_estacionalidad (Pico Máximo/Mínimo Anual, Actividad Regular).
*/
WITH tendencia_trimestral AS
(
	SELECT trimestre, mes, nombre_mes, SUM(monto_neto) ingreso_neto_mensual,
		COUNT(DISTINCT order_id_nk) total_ordenes,
        AVG(SUM(monto_neto)) OVER (ORDER BY trimestre, mes ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING) media_movil_3_meses
    FROM dm.fact_ventas fv
    INNER JOIN dm.dim_tiempo dt ON fv.tiempo_orden_key = dt.tiempo_key
    GROUP BY trimestre, mes, nombre_mes
), picos AS
(
	SELECT *, CASE
				WHEN ingreso_neto_mensual = MAX(ingreso_neto_mensual) OVER() THEN 'Pico Máximo Anual'
				WHEN ingreso_neto_mensual = MIN(ingreso_neto_mensual) OVER() THEN 'Pico Mínimo Anual'
				ELSE 'Actividad Regular' END AS etiqueta_estacionalidad,
		(ingreso_neto_mensual / SUM(ingreso_neto_mensual) OVER(PARTITION BY trimestre)) * 100  pct_trimestre
    FROM tendencia_trimestral
)
SELECT trimestre, nombre_mes, total_ordenes, ROUND(ingreso_neto_mensual, 2) ingreso_neto,
	ROUND(media_movil_3_meses, 2) media_movil_3_meses, ROUND(pct_trimestre, 2) pct_trimestre, etiqueta_estacionalidad
FROM picos
ORDER BY trimestre, mes;
