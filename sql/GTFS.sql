CREATE SCHEMA ptv;

-- ================================
-- DROP TABLES IF THEY ALREADY EXIST
-- ================================
DROP TABLE IF EXISTS ptv.shape_lines;
DROP TABLE IF EXISTS ptv.shapes;
DROP TABLE IF EXISTS ptv.stop_times;
DROP TABLE IF EXISTS ptv.stops;
DROP TABLE IF EXISTS ptv.trips;
DROP TABLE IF EXISTS ptv.routes;
DROP TABLE IF EXISTS ptv.calendar_dates;
DROP TABLE IF EXISTS ptv.calendar;
DROP TABLE IF EXISTS ptv.agency;


-- ================================
-- GTFS: AGENCY
-- ================================
CREATE TABLE ptv.agency (
  agency_id TEXT,
  agency_name TEXT,
  agency_url TEXT,
  agency_timezone TEXT,
  agency_lang TEXT
);

COPY ptv.agency
FROM '/home/data/gtfs/agency.txt'
DELIMITER ',' CSV HEADER;

-- ================================
-- GTFS: CALENDAR
-- ================================
CREATE TABLE ptv.calendar (
  service_id TEXT,
  monday INTEGER,
  tuesday INTEGER,
  wednesday INTEGER,
  thursday INTEGER,
  friday INTEGER,
  saturday INTEGER,
  sunday INTEGER,
  start_date DATE,
  end_date DATE
);

COPY ptv.calendar
FROM '/home/data/gtfs/calendar.txt'
DELIMITER ',' CSV HEADER;

-- ================================
-- GTFS: CALENDAR DATES
-- ================================
CREATE TABLE ptv.calendar_dates (
  service_id TEXT,
  date DATE,
  exception_type INTEGER
);

COPY ptv.calendar_dates
FROM '/home/data/gtfs/calendar_dates.txt'
DELIMITER ',' CSV HEADER;

-- ================================
-- GTFS: ROUTES
-- ================================
CREATE TABLE ptv.routes (
  route_id TEXT,
  agency_id TEXT,
  route_short_name TEXT,
  route_long_name TEXT,
  route_type INTEGER,
  route_color TEXT,
  route_text_color TEXT
);

COPY ptv.routes
FROM '/home/data/gtfs/routes.txt'
DELIMITER ',' CSV HEADER;

-- ================================
-- GTFS: SHAPES (Original Table)
-- ================================
CREATE TABLE ptv.shapes (
  shape_id TEXT,
  shape_pt_lat DOUBLE PRECISION,
  shape_pt_lon DOUBLE PRECISION,
  shape_pt_sequence INTEGER,
  shape_dist_traveled DOUBLE PRECISION
);

COPY ptv.shapes
FROM '/home/data/gtfs/shapes.txt'
DELIMITER ',' CSV HEADER;

-- ================================
-- GTFS: SHAPE_LINES (Optional – Derived Geometry)
-- ================================
-- Create a new table with LINESTRING geometry per shape_id
CREATE TABLE ptv.shape_lines AS
SELECT
  shape_id,
  ST_MakeLine(
    ST_SetSRID(ST_MakePoint(shape_pt_lon, shape_pt_lat), 4326)
    ORDER BY shape_pt_sequence
  ) AS geom
FROM ptv.shapes
GROUP BY shape_id;

-- ================================
-- GTFS: STOPS
-- ================================
CREATE TABLE ptv.stops (
  stop_id TEXT,
  stop_name TEXT,
  stop_lat DOUBLE PRECISION,
  stop_lon DOUBLE PRECISION,
  geom GEOMETRY(POINT, 4326)
);

COPY ptv.stops(stop_id, stop_name, stop_lat, stop_lon)
FROM '/home/data/gtfs/stops.txt'
DELIMITER ',' CSV HEADER;

-- Add geometry based on stop_lat/lon
UPDATE ptv.stops
SET geom = ST_SetSRID(ST_MakePoint(stop_lon, stop_lat), 4326);

-- ================================
-- GTFS: STOP_TIMES
-- ================================
CREATE TABLE ptv.stop_times (
  trip_id TEXT,
  arrival_time TEXT,
  departure_time TEXT,
  stop_id TEXT,
  stop_sequence INTEGER,
  stop_headsign TEXT,
  pickup_type INTEGER,
  drop_off_type INTEGER,
  shape_dist_traveled TEXT
);

COPY ptv.stop_times
FROM '/home/data/gtfs/stop_times.txt'
DELIMITER ',' CSV HEADER NULL '';

-- Step 2: Clean it
UPDATE ptv.stop_times
SET shape_dist_traveled = NULL
WHERE TRIM(shape_dist_traveled) = '';

-- Step 3: Convert it to a number
ALTER TABLE ptv.stop_times
ALTER COLUMN shape_dist_traveled TYPE DOUBLE PRECISION
USING shape_dist_traveled::DOUBLE PRECISION;

-- ================================
-- GTFS: TRIPS
-- ================================
CREATE TABLE ptv.trips (
  route_id TEXT,
  service_id TEXT,
  trip_id TEXT,
  shape_id TEXT,
  trip_headsign TEXT,
  direction_id INTEGER
);

COPY ptv.trips
FROM '/home/data/gtfs/trips.txt'
DELIMITER ',' CSV HEADER;
