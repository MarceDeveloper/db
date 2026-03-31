/*
15. Análisis de similitud semántica y ventas
Pregunta: Dado el producto más vendido históricamente, ¿cuál es el ingreso neto total de los 5 productos más similares semánticamente según su descripción?
Salida: product_name_objetivo, product_name_similar, monto_neto_acumulado.
*/
WITH Producto_Mas_Vendido AS
(
	SELECT dp.producto_key, dp.product_name, dp.descripcion_vector
	FROM dm.dim_producto dp
	INNER JOIN dm.fact_ventas fv ON dp.producto_key = fv.producto_key
	GROUP BY dp.producto_key, dp.product_name, dp.descripcion_vector
	ORDER BY sum(fv.monto_neto) DESC
	LIMIT 1
), Productos_Similares AS
(
	SELECT pmv.product_name Producto_TOP, dp.producto_key Producto_Key_Similar, dp.product_name Producto_Similar,
	(pmv.descripcion_vector <=> dp.descripcion_vector) distancia
	FROM dm.dim_producto dp
	CROSS JOIN Producto_Mas_Vendido pmv
	WHERE dp.producto_key <> pmv.producto_key
	ORDER BY distancia
	LIMIT 5
)
SELECT producto_top product_name_objetivo, producto_similar product_name_similar, SUM(fv.monto_neto) monto_neto_acumulado
FROM Productos_Similares ps
INNER JOIN dm.fact_ventas fv ON ps.producto_key_similar = fv.producto_key
GROUP BY ps.producto_top, ps.producto_similar
