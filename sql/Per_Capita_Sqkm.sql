-- Bus Suburb Per Capita--

CREATE TABLE mel_sal_bus_per_capita AS
SELECT
  suburb_name,
  population,
  avg_num_routes,
  area_sqkm,
  CASE
    WHEN population > 0 THEN ROUND((avg_num_routes / population) * 1000.0, 4)
    ELSE 0
  END AS routes_per_1000_people,
  geom
FROM mel_sal_bus_catch;

--Bus Suburb Per Square KM--

CREATE TABLE mel_sal_bus_per_sqkm AS
SELECT
  suburb_name,
  population,
  avg_num_routes,
  area_sqkm,
  CASE
    WHEN area_sqkm > 0 THEN ROUND((avg_num_routes / area_sqkm)::numeric, 4)
    ELSE 0
  END AS routes_per_sqkm,
  geom
FROM mel_sal_bus_catch;

-- Bus LGA Per Capita--

CREATE TABLE lga_bus_per_capita AS
SELECT
  lga_name,
  population,
  avg_num_routes,
  area_sqkm,
  CASE
    WHEN population > 0 THEN ROUND((avg_num_routes / population) * 1000.0, 4)
    ELSE 0
  END AS routes_per_1000_people,
  geom
FROM mel_lga_bus_catch;

-- Bus LGA Per Square KM--

CREATE TABLE lga_bus_per_sqkm AS
SELECT
  lga_name,
  population,
  avg_num_routes,
  area_sqkm,
  CASE
    WHEN area_sqkm > 0 THEN ROUND((avg_num_routes / area_sqkm)::numeric, 4)
    ELSE 0
  END AS routes_per_sqkm,
  geom
FROM mel_lga_bus_catch;