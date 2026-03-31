/*
2. Concentración de ingresos por cliente (Análisis Pareto 80/20)
Pregunta: ¿Qué clientes concentran la mayor proporción del ingreso neto total de la compañía y cuál es la contribución acumulada porcentual de cada cliente en la generación del 80% de las ventas, considerando el histórico completo de transacciones?
Salida: cliente, país, ingreso_neto_total, porcentaje_contribucion, porcentaje_acumulado_ingresos, clasificacion_pareto.
*/
WITH cliente_ingresos AS
(
	SELECT company_name cliente, country pais, sum(monto_neto) ingreso_neto_total
	FROM dm.dim_cliente dc
	INNER JOIN dm.fact_ventas fv on dc.cliente_key = fv.cliente_key
	GROUP BY company_name, country
), pct_contrib AS
(
	SELECT *, ROUND(ingreso_neto_total / sum(ingreso_neto_total) over () * 100, 2) porcentaje_contribucion
	FROM cliente_ingresos
)
SELECT *, sum(porcentaje_contribucion) over (order by porcentaje_contribucion DESC) porcentaje_acumulado_ingresos,
	case
		when sum(porcentaje_contribucion) over (order by porcentaje_contribucion DESC) <= 80 then 'Pareto80'
		else 'Pareto20' end clasificacion_pareto
FROM pct_contrib;
