/*
3. Evolución del ticket(monto_neto_total por orden) promedio por vendedor
Pregunta: ¿Cómo ha evolucionado el ticket promedio generado por cada vendedor a lo largo del tiempo y cuál es su variación porcentual intermensual (mes a mes) considerando el monto neto por orden?
Salida: empleado, anio, mes, total_ordenes, ingreso_neto_total, ticket_promedio, variacion_porcentual_ticket.
*/
WITH ResumenMensual AS (
    SELECT
        e.nombre_completo AS empleado, t.anio, t.mes,
        COUNT(DISTINCT f.order_id_nk) AS total_ordenes,
        SUM(f.monto_neto) AS ingreso_neto_total,
        SUM(f.monto_neto) / COUNT(DISTINCT f.order_id_nk) AS ticket_promedio
    FROM dm.fact_ventas f
    JOIN dm.dim_empleado e ON f.empleado_key = e.empleado_key
    JOIN dm.dim_tiempo t ON f.tiempo_orden_key = t.tiempo_key
    GROUP BY e.nombre_completo, t.anio, t.mes
), EvolucionTicket AS
(
    SELECT
        empleado, anio, mes, total_ordenes, ingreso_neto_total, ticket_promedio,
        LAG(ticket_promedio) OVER (PARTITION BY empleado ORDER BY anio, mes) AS ticket_promedio_anterior
    FROM ResumenMensual
)
SELECT
    empleado, anio, mes, total_ordenes, ingreso_neto_total,
    ROUND(ticket_promedio, 2) AS ticket_promedio,
    ROUND(((ticket_promedio - ticket_promedio_anterior) / ticket_promedio_anterior) * 100, 2) AS variacion_porcentual_ticket
FROM EvolucionTicket
ORDER BY empleado, anio, mes;
