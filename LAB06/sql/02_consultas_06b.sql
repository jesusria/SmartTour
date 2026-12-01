-- Lab 06b · Consultas SQL para el dashboard de Metabase
-- Adaptadas a nuestro modelo (columnas comprobadas en LAB05c/sql/06_hechos.sql).
-- En Metabase: + Nuevo → Consulta SQL → base de datos SmartTour DW → pegar UNA consulta.

-- =====================================================================
-- 1. Actividad turística por municipio + KPI
--    "Visitas a monumentos por cada 100 turistas alojados"
--    Primero se agrega cada tabla de hechos por separado (CTE) y después se une
--    por municipio: si uniéramos los hechos directamente se multiplicarían las filas.
-- =====================================================================
WITH reservas AS (
    SELECT municipio_key, SUM(turistas) AS total_turistas
    FROM fact_reservas_hotel
    GROUP BY municipio_key
),
visitas_monumentos AS (
    SELECT municipio_key, SUM(num_visitas) AS total_visitas_monumentos
    FROM fact_visitas_monumentos
    GROUP BY municipio_key
),
visitas_oficinas AS (
    SELECT municipio_key, SUM(num_visitas) AS total_visitas_oficinas
    FROM fact_visitas_oficinas
    GROUP BY municipio_key
)
SELECT
    m.nombre    AS municipio,
    m.provincia,
    COALESCE(r.total_turistas, 0)            AS turistas_hotel,
    COALESCE(vm.total_visitas_monumentos, 0) AS visitas_monumentos,
    COALESCE(vo.total_visitas_oficinas, 0)   AS visitas_oficinas,
    ROUND(COALESCE(vm.total_visitas_monumentos, 0) * 100.0
          / NULLIF(r.total_turistas, 0), 2)  AS visitas_monumentos_por_100_turistas
FROM dim_municipio m
LEFT JOIN reservas           r  ON m.municipio_key = r.municipio_key
LEFT JOIN visitas_monumentos vm ON m.municipio_key = vm.municipio_key
LEFT JOIN visitas_oficinas   vo ON m.municipio_key = vo.municipio_key
WHERE r.total_turistas IS NOT NULL
   OR vm.total_visitas_monumentos IS NOT NULL
   OR vo.total_visitas_oficinas IS NOT NULL      -- quita los municipios sin ninguna actividad
ORDER BY visitas_monumentos DESC;


-- =====================================================================
-- 2. KPI global para la tarjeta numérica (una sola fila)
--    Total de visitas / total de turistas × 100 (NO la media de los KPI municipales)
-- =====================================================================
WITH reservas AS (
    SELECT SUM(turistas) AS total_turistas FROM fact_reservas_hotel
),
monumentos AS (
    SELECT SUM(num_visitas) AS total_visitas FROM fact_visitas_monumentos
)
SELECT ROUND(monumentos.total_visitas * 100.0
             / NULLIF(reservas.total_turistas, 0), 2) AS visitas_por_100_turistas
FROM reservas
CROSS JOIN monumentos;
