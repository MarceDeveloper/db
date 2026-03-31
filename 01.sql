/*
1. Rentabilidad relativa del portafolio de productos
Pregunta: ¿Cuál es el desempeño financiero de cada producto dentro de su categoría, identificando su contribución porcentual al ingreso neto total de la categoría y su posición relativa en el ranking de rentabilidad?
Salida: categoria_producto, producto, ingreso_neto_total, participacion_porcentual_categoria, ranking_rentabilidad_categoria.
*/
WITH RentabilidadProducto AS (
    SELECT
        p.category_name AS categoria_producto, p.product_name AS producto,
        SUM(f.monto_neto) AS ingreso_neto_total
    FROM dm.fact_ventas f
    INNER JOIN dm.dim_producto p ON f.producto_key = p.producto_key
    GROUP BY p.category_name, p.product_name
)
SELECT
    categoria_producto, producto, ingreso_neto_total,
    ROUND((ingreso_neto_total / SUM(ingreso_neto_total) OVER (PARTITION BY categoria_producto)) * 100, 2) AS participacion_porcentual_categoria,
    DENSE_RANK() OVER (PARTITION BY categoria_producto ORDER BY ingreso_neto_total DESC) AS ranking_rentabilidad_categoria
FROM RentabilidadProducto
ORDER BY categoria_producto, ranking_rentabilidad_categoria;
