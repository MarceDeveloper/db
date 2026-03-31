/*
11. Identificación de clientes ancla en mercados nacionales emergentes
Pregunta: ¿Quiénes son nuestros clientes de alto valor ubicados en países con baja densidad de facturación (percentil inferior al 25%), y en qué ciudades operan, para identificar oportunidades de expansión nacional aprovechando el éxito individual de estos clientes estratégicos?
Salida: cliente, país, ciudad, ingreso_cliente_neto, ingreso_total_pais, categoria_oportunidad.
*/
WITH metrica_pais AS
(
    SELECT country, SUM(monto_neto) ingreso_total_pais, COUNT(DISTINCT dc.cliente_key) cantidad_clientes_pais
    FROM dm.dim_cliente dc
    INNER JOIN dm.fact_ventas fv ON dc.cliente_key = fv.cliente_key
    GROUP BY dc.country
), ranking_paises AS
(
    SELECT *, PERCENT_RANK() OVER (ORDER BY ingreso_total_pais ASC) percentil_pais
    FROM metrica_pais
), detalle_clientes AS
(
    SELECT company_name, city, country, SUM(monto_neto) ingreso_cliente_neto,
        PERCENT_RANK() OVER (ORDER BY SUM(monto_neto) ASC) percentil_cliente
    FROM dm.dim_cliente dc
    INNER JOIN dm.fact_ventas fv ON dc.cliente_key = fv.cliente_key
    GROUP BY company_name, city, country
)
SELECT c.company_name cliente, c.country pais, c.city ciudad,
    ROUND(c.ingreso_cliente_neto, 2) ingreso_cliente_neto,
    ROUND(p.ingreso_total_pais, 2) ingreso_total_pais,
    CASE
        WHEN c.percentil_cliente >= 0.75 AND p.percentil_pais <= 0.25
        THEN 'Mercado Nuevo con Cliente Fuerte'
        ELSE 'Segmento Regular' END categoria_oportunidad
FROM detalle_clientes c
INNER JOIN ranking_paises p ON c.country = p.country
ORDER BY c.ingreso_cliente_neto DESC;
