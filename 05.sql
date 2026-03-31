/*
5. Análisis de eficiencia comercial y posicionamiento de fuerza de ventas
Pregunta: ¿Cómo se posiciona cada vendedor en términos de eficiencia operativa y comercial, evaluando su capacidad de diversificación de catálogo (productos únicos vendidos) y la desviación porcentual de su desempeño (ingreso_neto_total) respecto a la mediana (percentil 50) de ingresos del equipo, con el fin de identificar líderes de alto rendimiento y áreas críticas para capacitación?
Salida: empleado, total_ordenes, total_productos, diversidad_productos_promedio, ingreso_neto_total, rendimiento_vs_mediana_pct
*/
WITH empleado_pedidos AS
(
	SELECT nombre_completo empleado, count(distinct order_id_nk) total_ordenes, count(distinct producto_key) total_productos,
		(count(distinct producto_key)::float/count(distinct order_id_nk)) diversidad_productos_promedio, sum(monto_neto) ingreso_neto_total
	FROM dm.dim_empleado de
	INNER JOIN dm.fact_ventas fv ON de.empleado_key = fv.empleado_key
	GROUP BY nombre_completo
), obtener_mediana AS
(
	SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY ingreso_neto_total) mediana_ingresos
	FROM empleado_pedidos
)
SELECT empleado, total_ordenes, total_productos, diversidad_productos_promedio, ingreso_neto_total,
	((ingreso_neto_total - mediana_ingresos) / mediana_ingresos) * 100 rendimiento_vs_mediana_pct
FROM empleado_pedidos
CROSS JOIN obtener_mediana
ORDER BY rendimiento_vs_mediana_pct DESC;
