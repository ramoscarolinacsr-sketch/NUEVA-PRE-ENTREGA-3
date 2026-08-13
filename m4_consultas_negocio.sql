-- m4_consultas_negocio.sql
-- Módulo 4 - Consultas de negocio sobre Ventas_Tech_DB
-- Requiere que las tablas de la base (categorias, clientes, productos, ventas)
-- ya existan y tengan datos cargados (ver script de definición e inserción aparte).

-- Consulta 1 — Resumen ejecutivo mensual
-- Total facturado, cantidad de pedidos y ticket promedio por mes
SELECT
    EXTRACT(MONTH FROM fecha_venta)        AS mes,
    SUM(cantidad * precio_unitario)        AS total_facturado,
    COUNT(*)                               AS cantidad_pedidos,
    AVG(cantidad * precio_unitario)        AS ticket_promedio
FROM ventas
GROUP BY EXTRACT(MONTH FROM fecha_venta)
ORDER BY mes;


-- Consulta 2 — Ranking de productos (Top 5 por total facturado)
SELECT
    id_producto,
    SUM(cantidad)                          AS unidades_vendidas,
    SUM(cantidad * precio_unitario)        AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC
LIMIT 5;


-- Consulta 3 — Clientes recurrentes
-- Clientes con más de un pedido: cantidad de pedidos y total gastado
SELECT
    id_cliente,
    COUNT(*)                               AS cantidad_pedidos,
    SUM(cantidad * precio_unitario)        AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;


-- Consulta 4 — Meses por encima/por debajo del promedio
-- Total facturado por mes, etiquetado contra el promedio mensual general
SELECT
    mes,
    total_facturado,
    CASE
        WHEN total_facturado > (
                SELECT AVG(total_mes)
                FROM (
                    SELECT SUM(cantidad * precio_unitario) AS total_mes
                    FROM ventas
                    GROUP BY EXTRACT(MONTH FROM fecha_venta)
                ) AS totales_por_mes
             )
            THEN 'Por encima'
        ELSE 'Por debajo'
    END                                     AS comparacion_promedio
FROM (
    SELECT
        EXTRACT(MONTH FROM fecha_venta)    AS mes,
        SUM(cantidad * precio_unitario)    AS total_facturado
    FROM ventas
    GROUP BY EXTRACT(MONTH FROM fecha_venta)
) AS resumen_mensual
ORDER BY mes;


-- Hallazgos
--
-- 1) El producto 1 (Laptop Pro 15) concentra el 56% de la facturación total
--    ($3.600 de $6.444), a pesar de representar apenas 3 de las 25 unidades
--    vendidas: es alto valor unitario, no alto volumen.
--
-- 2) Los 5 clientes cargados son recurrentes: todos realizaron exactamente
--    2 pedidos cada uno, por lo que el 100% de la cartera actual es "activa"
--    y ningún cliente compró una sola vez.
--
-- 3) Todas las ventas cargadas corresponden a marzo de 2024, por lo tanto,
--    para hacer un mejor análisis y registrar productos estacionales deberíamos
--    tener más ventas cargadas.
