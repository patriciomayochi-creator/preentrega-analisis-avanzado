
-- PRE-ENTREGA: ANALISIS AVANZADO DE VENTAS
-- Autor: Patricio Mayochi
-- Base de datos: retail_project
-- Objetivo: analizar las ventas mensuales por categoria
-- mediante CTEs, Window Functions y logica condicional.


-- CTE 1: Agrupar las ventas por mes y categoria.
-- Se relacionan las tablas ventas, productos y categorias.
-- Se calcula el monto total de ventas de cada grupo.

WITH ventas_mensuales AS (
    SELECT
        DATE_TRUNC('month', v.fecha_venta)::DATE AS mes,
        COALESCE(c.nombre, p.categoria, 'Sin categoría') AS categoria,
        SUM(v.cantidad * v.precio_unitario) AS monto
    FROM ventas v
    INNER JOIN productos p
        ON v.id_producto = p.id_producto
    LEFT JOIN categorias c
        ON p.id_categoria = c.id_categoria
    GROUP BY 1, 2
),

-- CTE 2: Calcular ranking mensual, ventas acumuladas
-- y promedio historico mediante Window Functions.

metricas_ventana AS (
    SELECT
        mes,
        categoria,
        monto,

        -- Ranking de categorias dentro de cada mes.
        RANK() OVER (
            PARTITION BY mes
            ORDER BY monto DESC
        ) AS ranking,

        -- Ventas acumuladas por categoria.
        SUM(monto) OVER (
            PARTITION BY categoria
            ORDER BY mes
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS ventas_acumuladas,

        -- Promedio historico mensual por categoria.
        AVG(monto) OVER (
            PARTITION BY categoria
        ) AS promedio_historico

    FROM ventas_mensuales
)

-- Consulta final: generar el reporte y comparar
-- las ventas mensuales con el promedio historico.

SELECT
    mes,
    categoria,
    ROUND(monto, 2) AS venta_total,
    ranking,
    ROUND(ventas_acumuladas, 2) AS ventas_acumuladas,
    CASE
        WHEN monto >= promedio_historico THEN 'Exitoso'
        ELSE 'Bajo el promedio'
    END AS comparativa
FROM metricas_ventana
ORDER BY mes ASC, ranking ASC, categoria ASC;
