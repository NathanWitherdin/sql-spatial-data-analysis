-- First Single-Step query- Let run for over 1 hour and still no result--

EXPLAIN ANALYSE 
CREATE TABLE mel_sal_bus_catch_single_step AS
WITH res_mb AS (
  SELECT 
    mb_code21,
    ST_Transform(wkb_geometry, 7855) AS geom_7855
  FROM ptv.mb2021_mel
  WHERE mb_cat21 = 'Residential'
),
bus_stop_buffer AS (
  SELECT 
    stop_id,
    route_number,
    ST_Buffer(geom, 400) AS buffer_geom
  FROM ptv.mel_stops
  WHERE vehicle = 'Bus'
),
routes_per_mb AS (
  SELECT 
    m.mb_code21,
    COUNT(DISTINCT b.route_number) AS routes_n
  FROM res_mb m
  JOIN bus_stop_buffer b
    ON ST_Intersects(m.geom_7855, b.buffer_geom)
  GROUP BY m.mb_code21
)
SELECT 
  s.sal_name_2021 AS suburb_name,
  SUM(p.person) AS population,
  ROUND((SUM(ST_Area(m.geom_7855)) / 1000000.0)::numeric, 2) AS area_sqkm,
  ROUND(AVG(COALESCE(r.routes_n, 0))::numeric, 2) AS avg_num_routes,
  ST_Union(m.geom_7855) AS geom
FROM ptv.sal2021 s
JOIN res_mb m ON s.mb_code_2021 = m.mb_code21
JOIN ptv.mb_pop2021 p ON s.mb_code_2021 = p.mb_code_2021
LEFT JOIN routes_per_mb r ON m.mb_code21 = r.mb_code21
GROUP BY s.sal_name_2021;

-- Second Single-Step query. Produced correct rows but averages were incorrect.--

EXPLAIN ANALYSE
CREATE TABLE mel_sal_bus_catch_test AS
SELECT
  s.sal_name_2021 AS suburb_name,
  SUM(p.person) AS population,
  ROUND((SUM(ST_Area(m.geom_7855)) / 1000000.0)::numeric, 2) AS area_sqkm,
  ROUND(AVG(COALESCE(r.routes_n, 0))::numeric, 2) AS avg_num_routes,
  ST_Union(m.geom_7855) AS geom
FROM ptv.sal2021 s
JOIN ptv.mb2021_mel m ON s.mb_code_2021 = m.mb_code21
JOIN ptv.mb_pop2021 p ON s.mb_code_2021 = p.mb_code_2021
LEFT JOIN (
  SELECT
    m.mb_code21,
    COUNT(DISTINCT route_number || '_' || route_name) AS routes_n
  FROM ptv.mb2021_mel m
  JOIN (
    SELECT
      stop_id,
      route_number,
      route_name,
      ST_Buffer(geom, 400) AS buffer_geom
    FROM ptv.mel_stops
    WHERE vehicle = 'Bus'
  ) stops_buf ON ST_Intersects(m.geom_7855, stops_buf.buffer_geom)
  WHERE m.mb_cat21 = 'Residential'
  GROUP BY m.mb_code21
) r ON m.mb_code21 = r.mb_code21
GROUP BY s.sal_name_2021;

