/*
10. Clasificación estratégica de cartera de clientes mediante distribución de valor (segmentación dinámica)
Pregunta: ¿Cuál es la composición de nuestra cartera de clientes basada en su valor económico generado, clasificándolos en segmentos de Alto Valor (Top 20%), Valor Medio (Siguientes 60%) y Bajo Valor (Restante 20%), utilizando el ingreso neto total acumulado para identificar a los clientes más críticos para la sostenibilidad financiera de la compañía?
Salida: cliente, país, frecuencia_ordenes, ingreso_neto_total, ranking_posicion_pct, segmento_economico.
*/
WITH ventas_clientes AS
(
    SELECT dc.cliente_key, company_name, country, SUM(monto_neto) ingreso_neto_total,
        COUNT(DISTINCT order_id_nk) frecuencia_ordenes
    FROM dm.dim_cliente dc
    INNER JOIN dm.fact_ventas fv ON dc.cliente_key = fv.cliente_key
    GROUP BY dc.cliente_key, company_name, country
), distribucion_percentil AS
(
    SELECT *, PERCENT_RANK() OVER (ORDER BY ingreso_neto_total ASC) percentil_valor
    FROM ventas_clientes
)
SELECT company_name cliente, country pais, frecuencia_ordenes, ROUND(ingreso_neto_total, 2) ingreso_neto_total,
	ROUND(percentil_valor::NUMERIC * 100, 2) ranking_posicion_pct,
    CASE
        WHEN percentil_valor >= 0.80 THEN 'Alto Valor'
        WHEN percentil_valor >= 0.20 THEN 'Valor Medio'
        ELSE 'Bajo Valor' END segmento_economico
FROM distribucion_percentil
ORDER BY ingreso_neto_total DESC;
