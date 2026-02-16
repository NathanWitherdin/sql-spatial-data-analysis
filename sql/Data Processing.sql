-- STEP 1: Reproject geometry of stops to EPSG:7855 (meters)
ALTER TABLE ptv.stops DROP COLUMN IF EXISTS geom;

ALTER TABLE ptv.stops ADD COLUMN geom geometry(Point, 7855);

UPDATE ptv.stops
SET geom = ST_Transform(
              ST_SetSRID(ST_MakePoint(stop_lon::double precision, stop_lat::double precision), 4326),
              7855
          );

-- Add spatial index to reprojected stops geometry
CREATE INDEX IF NOT EXISTS idx_stops_geom ON ptv.stops USING GIST(geom);

-- STEP 2: Filter mesh blocks to Greater Melbourne
CREATE TABLE mb2021_mel AS
SELECT *
FROM ptv.mb2021
WHERE gcc_name21 = 'Greater Melbourne';

-- Add spatial index to raw geometry (wkb_geometry)
CREATE INDEX IF NOT EXISTS idx_mb2021mel_wkb_geom ON mb2021_mel USING GIST(wkb_geometry);

-- Reproject mesh block geometry and add spatial index
ALTER TABLE ptv.mb2021_mel ADD COLUMN geom_7855 geometry(Multipolygon, 7855);

UPDATE ptv.mb2021_mel
SET geom_7855 = ST_Transform(wkb_geometry, 7855);

CREATE INDEX IF NOT EXISTS idx_mb2021mel_geom_7855 ON ptv.mb2021_mel USING GIST(geom_7855);

-- STEP 3: Create city-wide boundary from mesh blocks to ensure final output is in correct location
CREATE TABLE melbourne AS
SELECT
  'Melbourne Metropolitan' AS name,
  ST_Union(wkb_geometry) AS geom
FROM mb2021_mel;

-- STEP 4: Create filtered and cleaned set of Melbourne stops
DROP TABLE IF EXISTS mel_stops;

CREATE TABLE mel_stops AS
SELECT DISTINCT
    s.stop_id,
    s.stop_name,
    s.geom,
    COALESCE(
        NULLIF(TRIM(r.route_short_name), ''),
        NULLIF(TRIM(r.route_long_name), ''),
        'Unknown'
    ) AS route_number,
    r.route_long_name AS route_name,
    CASE
        WHEN r.route_type::int = 0 THEN 'Tram'
        WHEN r.route_type::int = 2 THEN 'Train'
        WHEN r.route_type::int = 3 THEN 'Bus'
        ELSE 'Unknown'
    END AS vehicle
FROM ptv.stops s
JOIN ptv.stop_times st ON s.stop_id = st.stop_id
JOIN ptv.trips t ON st.trip_id = t.trip_id
JOIN ptv.routes r ON t.route_id = r.route_id
WHERE r.route_type::int IN (0, 2, 3)
  AND EXISTS (
    SELECT 1
    FROM ptv.mb2021_mel m
    WHERE ST_Intersects(s.geom, m.geom_7855)
  );

-- Add indexes to speed up joins for mel_stops
CREATE INDEX IF NOT EXISTS idx_routes_route_id ON ptv.routes(route_id);
CREATE INDEX IF NOT EXISTS idx_trips_trip_id_route_id ON ptv.trips(trip_id, route_id);
CREATE INDEX IF NOT EXISTS idx_stop_times_stop_id_trip_id ON ptv.stop_times(stop_id, trip_id);

-- STEP 5: Create buffer zones around bus stops
DROP TABLE IF EXISTS mel_stop_buffer;

CREATE TABLE mel_stop_buffer AS
SELECT
  stop_id,
  route_number,
  route_name,
  vehicle,
  ST_Buffer(geom, 400) AS buffer_geom
FROM ptv.mel_stops
WHERE vehicle = 'Bus';

-- Add spatial index on buffer geometry
CREATE INDEX IF NOT EXISTS idx_stop_buffer_geom ON mel_stop_buffer USING GIST(buffer_geom);

-- STEP 6: Create residential mesh blocks only
DROP TABLE IF EXISTS mel_res_mb;

CREATE TABLE mel_res_mb AS
SELECT
    mb_code21,
    mb_cat21,
    ST_Transform(wkb_geometry, 7855) AS geom_7855
FROM ptv.mb2021_mel
WHERE mb_cat21 = 'Residential';

-- Add spatial index on residential mesh blocks
CREATE INDEX IF NOT EXISTS idx_mel_res_mb_geom ON mel_res_mb USING GIST(geom_7855);

-- STEP 7: Assign routes to mesh blocks using buffer intersection
DROP TABLE IF EXISTS mb_bus_routes;

CREATE TABLE mb_bus_routes AS
SELECT
  m.mb_code21,
  m.geom_7855,
  b.route_number
FROM ptv.mb2021_mel m
JOIN mel_res_mb r ON m.mb_code21 = r.mb_code21
JOIN mel_stop_buffer b
  ON ST_Intersects(m.geom_7855, b.buffer_geom);

-- STEP 8: Calculate route coverage by suburb
DROP TABLE IF EXISTS mel_sal_bus_catch;

CREATE TABLE mel_sal_bus_catch AS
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
    FROM mb_bus_routes
    GROUP BY mb_code21
) r ON s.mb_code_2021 = r.mb_code21
GROUP BY s.sal_name_2021;

-- Add indexes to support joins for catchment summary
CREATE INDEX IF NOT EXISTS idx_sal2021_mbcode ON ptv.sal2021(mb_code_2021);
CREATE INDEX IF NOT EXISTS idx_pop_mbcode ON ptv.mb_pop2021(mb_code_2021);
