/*
14. Análisis de afinidad de perfiles organolépticos y sinergia de compra
Pregunta: ¿Cuáles son las duplas de sabores que presentan la mayor recurrencia de compra conjunta dentro de una misma orden y qué impacto tienen en el ingreso neto total, para identificar patrones de preferencia sensorial que guíen el desarrollo de nuevos productos y campañas de marketing cruzado?
Salida: sabor_A, sabor_B, frecuencia_coocurrencia, monto_transaccion_total, rank_monto_trans_total.
*/
WITH ventas_sabor AS
(
    SELECT order_id_nk, monto_neto, nombre_sabor
	FROM dm.fact_ventas fv
    INNER JOIN dm.producto_sabor ps ON fv.producto_key = ps.producto_key
    INNER JOIN dm.dim_sabores ds ON ps.sabor_key = ds.sabor_key
), duplas_sabores AS
(
    SELECT v1.nombre_sabor sabor_A, v2.nombre_sabor sabor_B, (v1.monto_neto + v2.monto_neto) monto_transaccion
    FROM ventas_sabor v1
    INNER JOIN ventas_sabor v2 ON v1.order_id_nk = v2.order_id_nk AND v1.nombre_sabor < v2.nombre_sabor
)
SELECT sabor_A, sabor_B, COUNT(*) frecuencia_coocurrencia, ROUND(SUM(monto_transaccion), 2) monto_transaccion_total,
    DENSE_RANK() OVER (ORDER BY SUM(monto_transaccion) DESC) rank_monto_trans_total
FROM duplas_sabores
GROUP BY sabor_A, sabor_B
ORDER BY monto_transaccion_total DESC
LIMIT 15;
