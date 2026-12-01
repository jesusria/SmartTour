-- Lab 06c · Siete tipos de gráfico + mapa de oficinas
-- Adaptadas a nuestro modelo. Diferencias con el enunciado:
--   * No hay fecha de reserva: se usa fecha_entrada_key (llegada al hotel).
--   * dim_oficina_turismo no tiene municipio_key (dimensiones independientes,
--     modelo en estrella): el municipio de la oficina se toma de la tabla de hechos.

-- =====================================================================
-- Gráfico 1 · Barras · Reservas por categoría hotelera (estrellas)
-- Se usa la columna numérica «estrellas» del ETL: «categoria» viene escrita de
-- varias formas en el CSV («2ª - 2 Estrellas», «3 Estrellas»...) y con tildes rotas.
-- =====================================================================
SELECT
    COALESCE(h.estrellas || ' ★', 'Sin categoría') AS categoria,
    COUNT(*)          AS total_reservas,
    SUM(r.turistas)   AS total_turistas,
    SUM(r.importe)    AS ingresos_totales
FROM fact_reservas_hotel r
JOIN dim_hotel h ON r.hotel_key = h.hotel_key
GROUP BY h.estrellas
ORDER BY h.estrellas;


-- =====================================================================
-- Gráfico 2 · Líneas · Evolución mensual de turistas (por mes de llegada)
-- =====================================================================
SELECT
    DATE_TRUNC('month', f.fecha)::date AS mes,
    SUM(r.turistas) AS total_turistas,
    SUM(r.importe)  AS ingresos
FROM fact_reservas_hotel r
JOIN dim_fecha f ON r.fecha_entrada_key = f.fecha_key
GROUP BY DATE_TRUNC('month', f.fecha)
ORDER BY mes;


-- =====================================================================
-- Gráfico 3 · Histograma · Duración de las estancias
-- En nuestros datos las estancias van de 1 a 7 noches, así que se muestra
-- cada número de noches (si hubiera estancias largas, convendría agrupar en intervalos).
-- =====================================================================
SELECT
    noches,
    COUNT(*)      AS numero_reservas,
    SUM(turistas) AS total_turistas
FROM fact_reservas_hotel
WHERE noches > 0
GROUP BY noches
ORDER BY noches;


-- =====================================================================
-- Gráfico 4 · Dispersión · Turistas alojados vs. visitas a monumentos
-- =====================================================================
WITH turistas AS (
    SELECT municipio_key, SUM(turistas) AS total_turistas
    FROM fact_reservas_hotel GROUP BY municipio_key
),
visitas AS (
    SELECT municipio_key, SUM(num_visitas) AS total_visitas
    FROM fact_visitas_monumentos GROUP BY municipio_key
)
SELECT
    m.nombre AS municipio,
    COALESCE(t.total_turistas, 0) AS turistas,
    COALESCE(v.total_visitas, 0)  AS visitas_monumentos
FROM dim_municipio m
LEFT JOIN turistas t ON m.municipio_key = t.municipio_key
LEFT JOIN visitas  v ON m.municipio_key = v.municipio_key
WHERE m.municipio_key <> 0              -- fuera el miembro «DESCONOCIDO»
  AND (COALESCE(t.total_turistas, 0) > 0 OR COALESCE(v.total_visitas, 0) > 0);


-- =====================================================================
-- Gráfico 5 · Circular · Reparto de turistas por provincia (%)
-- =====================================================================
WITH turistas_provincia AS (
    SELECT m.provincia, SUM(r.turistas) AS total_turistas
    FROM fact_reservas_hotel r
    JOIN dim_municipio m ON r.municipio_key = m.municipio_key
    GROUP BY m.provincia
)
SELECT
    provincia,
    total_turistas,
    ROUND(total_turistas * 100.0 / NULLIF(SUM(total_turistas) OVER (), 0), 2) AS porcentaje
FROM turistas_provincia
ORDER BY total_turistas DESC;


-- =====================================================================
-- Gráfico 6 · Tabla · Top 20 municipios por actividad turística
-- =====================================================================
WITH reservas AS (
    SELECT municipio_key, SUM(turistas) AS turistas, SUM(importe) AS ingresos
    FROM fact_reservas_hotel GROUP BY municipio_key
),
monumentos AS (
    SELECT municipio_key, SUM(num_visitas) AS visitas_monumentos
    FROM fact_visitas_monumentos GROUP BY municipio_key
),
oficinas AS (
    SELECT municipio_key, SUM(num_visitas) AS visitas_oficinas
    FROM fact_visitas_oficinas GROUP BY municipio_key
)
SELECT
    m.nombre AS municipio,
    m.provincia,
    COALESCE(r.turistas, 0)            AS turistas,
    COALESCE(r.ingresos, 0)            AS ingresos,
    COALESCE(mo.visitas_monumentos, 0) AS visitas_monumentos,
    COALESCE(o.visitas_oficinas, 0)    AS visitas_oficinas
FROM dim_municipio m
LEFT JOIN reservas   r  ON m.municipio_key = r.municipio_key
LEFT JOIN monumentos mo ON m.municipio_key = mo.municipio_key
LEFT JOIN oficinas   o  ON m.municipio_key = o.municipio_key
ORDER BY turistas DESC
LIMIT 20;


-- =====================================================================
-- Gráfico 7 · Mapa de puntos · Turistas alojados por municipio
-- Los alias latitude / longitude ayudan a que Metabase reconozca las coordenadas.
-- =====================================================================
SELECT
    m.nombre    AS municipio,
    m.provincia,
    m.latitud   AS latitude,
    m.longitud  AS longitude,
    SUM(r.turistas) AS total_turistas
FROM fact_reservas_hotel r
JOIN dim_municipio m ON r.municipio_key = m.municipio_key
WHERE m.latitud IS NOT NULL AND m.longitud IS NOT NULL
GROUP BY m.municipio_key, m.nombre, m.provincia, m.latitud, m.longitud
ORDER BY total_turistas DESC;


-- =====================================================================
-- Extra · Mapa de oficinas de turismo (posición aproximada: centro del municipio)
-- El municipio sale de la tabla de hechos (v.municipio_key), no de dim_oficina_turismo.
-- Se excluye el municipio 0 «DESCONOCIDO» (oficina de Madrid), que no tiene coordenadas.
-- =====================================================================
SELECT
    o.oficina_key,
    o.nombre    AS oficina,
    m.nombre    AS municipio,
    m.provincia,
    m.latitud   AS latitude,
    m.longitud  AS longitude,
    SUM(v.num_visitas) AS total_visitas
FROM fact_visitas_oficinas v
JOIN dim_oficina_turismo o ON v.oficina_key   = o.oficina_key
JOIN dim_municipio       m ON v.municipio_key = m.municipio_key
WHERE m.latitud  BETWEEN 35 AND 45
  AND m.longitud BETWEEN -12 AND 5
GROUP BY o.oficina_key, o.nombre, m.nombre, m.provincia, m.latitud, m.longitud
ORDER BY total_visitas DESC;
