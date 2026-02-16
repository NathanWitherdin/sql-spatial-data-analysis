-- Tram Suburb Catchment--

DROP TABLE IF EXISTS mel_tramstop_buffer;

CREATE TABLE mel_tramstop_buffer AS
SELECT
  stop_id,
  route_number,
  route_name,
  vehicle,
  ST_Buffer(geom, 400) AS buffer_geom
FROM ptv.mel_stops
WHERE vehicle = 'Tram';

DROP TABLE IF EXISTS mb_tram_routes;

CREATE TABLE mb_tram_routes AS
SELECT
  m.mb_code21,
  m.geom_7855,
  b.route_number
FROM ptv.mb2021_mel m
JOIN mel_tramstop_buffer b
  ON ST_Intersects(m.geom_7855, b.buffer_geom);


DROP TABLE IF EXISTS me_sal_tram_catch;

CREATE TABLE mel_sal_tram_catch AS
SELECT
  s.sal_name_2021 AS suburb_name,
  SUM(p.person) AS population,
  ROUND((SUM(ST_Area(m.geom_7855)) / 1000000.0)::numeric, 2) AS area_sqkm,
  COALESCE(ROUND(AVG(r.routes_n)::numeric, 2), 0) AS avg_num_routes,
  ST_Union(m.geom_7855) AS geom
FROM ptv.sal2021 s
JOIN ptv.mb2021_mel m ON s.mb_code_2021 = m.mb_code21
JOIN ptv.mb_pop2021 p ON s.mb_code_2021 = p.mb_code_2021
LEFT JOIN (
    SELECT
      mb_code21,
      COUNT(DISTINCT route_number) AS routes_n
    FROM mb_tram_routes
    GROUP BY mb_code21
) r ON s.mb_code_2021 = r.mb_code21
GROUP BY s.sal_name_2021;

-- Train Suburb Catchment--

DROP TABLE IF EXISTS mel_trainstop_buffer;

CREATE TABLE mel_trainstop_buffer AS
SELECT
  stop_id,
  route_number,
  route_name,
  vehicle,
  ST_Buffer(geom, 400) AS buffer_geom
FROM ptv.mel_stops
WHERE vehicle = 'Train';

DROP TABLE IF EXISTS mb_train_routes;

CREATE TABLE mb_train_routes AS
SELECT
  m.mb_code21,
  m.geom_7855,
  b.route_number
FROM ptv.mb2021_mel m
JOIN mel_trainstop_buffer b
  ON ST_Intersects(m.geom_7855, b.buffer_geom);

DROP TABLE IF EXISTS mel_sal_train_catch;

CREATE TABLE mel_sal_train_catch AS
SELECT
  s.sal_name_2021 AS suburb_name,
  SUM(p.person) AS population,
  ROUND((SUM(ST_Area(m.geom_7855)) / 1000000.0)::numeric, 2) AS area_sqkm,
  COALESCE(ROUND(AVG(r.routes_n)::numeric, 2), 0) AS avg_num_routes,
  ST_Union(m.geom_7855) AS geom
FROM ptv.sal2021 s
JOIN ptv.mb2021_mel m ON s.mb_code_2021 = m.mb_code21
JOIN ptv.mb_pop2021 p ON s.mb_code_2021 = p.mb_code_2021
LEFT JOIN (
    SELECT
      mb_code21,
      COUNT(DISTINCT route_number) AS routes_n
    FROM mb_train_routes
    GROUP BY mb_code21
) r ON s.mb_code_2021 = r.mb_code21
GROUP BY s.sal_name_2021;