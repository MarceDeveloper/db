/*
6. Identificación de tendencias de crecimiento en ventas
Pregunta: ¿Cuál es la tendencia de crecimiento del ingreso neto de ventas a lo largo del tiempo y cómo se comporta la variación porcentual mensual del ingreso respecto al mes anterior, permitiendo identificar periodos de expansión o contracción del negocio?
Salida: anio, mes, ingreso_neto_mes_actual, ingreso_neto_mes_anterior, variacion_porcentual_mensual, tendencia_ventas
*/
WITH ingreso_mensual AS
(
	SELECT anio, mes, sum(monto_neto) ingreso_neto_mes_actual,
			lag(sum(monto_neto)) over (order by anio, mes) ingreso_neto_mes_anterior
	FROM dm.dim_tiempo dt
	INNER JOIN dm.fact_ventas fv ON fv.tiempo_orden_key = dt.tiempo_key
	GROUP BY anio, mes
), variacion_pct AS
(
	SELECT *, round(((ingreso_neto_mes_actual-ingreso_neto_mes_anterior)/ingreso_neto_mes_anterior)*100,2) variacion_porcentual_mensual
	FROM ingreso_mensual
)
SELECT *,
	CASE
		WHEN variacion_porcentual_mensual IS NULL THEN 'Primer Mes'
		WHEN variacion_porcentual_mensual > 0 THEN 'Expansión'
		ELSE 'Contracción' END tendencia_ventas
FROM variacion_pct
ORDER BY anio, mes;
