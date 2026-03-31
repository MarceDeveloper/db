/*
9. Detección de anomalías en el comportamiento de ventas
Pregunta: ¿En qué meses el ingreso neto ha operado fuera de su rango de comportamiento normal, excediendo los límites de confianza establecidos por el promedio histórico ± dos desviaciones estándar, para distinguir entre fluctuaciones naturales del mercado y anomalías críticas (picos o caídas) que requieren investigación?
Salida: anio, nombre_mes, ingreso_neto_mensual, promedio_historico, score_desviacion, clasificacion_anomalia.
*/
WITH ingresos_mensuales AS
(
    SELECT anio, mes, nombre_mes, SUM(monto_neto) ingreso_neto_mensual
    FROM dm.dim_tiempo dt
    INNER JOIN dm.fact_ventas fv ON dt.tiempo_key = fv.tiempo_orden_key
    GROUP BY anio, mes, nombre_mes
), estadisticas AS
(
    SELECT *, AVG(ingreso_neto_mensual) OVER() promedio_historico, STDDEV(ingreso_neto_mensual) OVER() desviacion_estandar
    FROM ingresos_mensuales
), anomalias AS
(
    SELECT *, (ingreso_neto_mensual - promedio_historico) / NULLIF(desviacion_estandar, 0) puntuacion,
        CASE
            WHEN ingreso_neto_mensual > (promedio_historico + (2 * desviacion_estandar)) THEN 'Pico de Ventas'
            WHEN ingreso_neto_mensual < (promedio_historico - (2 * desviacion_estandar)) THEN 'Caída Crítica'
            ELSE 'Normal' END clasificacion_anomalia
    FROM estadisticas
)
SELECT anio, nombre_mes, ROUND(ingreso_neto_mensual, 2) ingreso_neto_mensual, ROUND(promedio_historico, 2) promedio_historico,
    ROUND(puntuacion, 2) score_desviacion, clasificacion_anomalia
FROM anomalias
ORDER BY anio DESC, mes DESC;
