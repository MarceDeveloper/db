/*
4. Identificación de productos con alta dependencia de descuentos
Pregunta: ¿Qué productos presentan una alta dependencia de estrategias de descuento para sostener su volumen de ventas, considerando su ingreso total de descuento sobre el ingreso total sin descuento (ingreso_bruto) del producto?
Salida: producto, categoria_producto, volumen_unidades_vendidas, ingreso_sin_descuento, ingreso_con_descuento, porcentaje_dependencia
*/
WITH producto_ingresos AS
(
	SELECT product_name producto, category_name categoria_producto,
		sum(cantidad) volumen_unidades_vendidas,
		sum(monto_bruto) ingreso_sin_descuento,
		sum(monto_descuento) ingreso_con_descuento
	FROM dm.dim_producto dp
	INNER JOIN dm.fact_ventas fv ON dp.producto_key = fv.producto_key
	WHERE descuento > 0
	GROUP BY product_name, category_name
), dependencia AS
(
	SELECT *, round(ingreso_con_descuento/ingreso_sin_descuento * 100,3) porcentaje_dependencia
	FROM producto_ingresos
)
SELECT *
FROM dependencia
WHERE porcentaje_dependencia > (SELECT percentile_cont(0.75) WITHIN GROUP (ORDER BY porcentaje_dependencia) FROM dependencia)
ORDER BY porcentaje_dependencia DESC;
