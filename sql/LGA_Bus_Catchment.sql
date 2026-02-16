-- LGA Bus Catchment--

DROP TABLE IF EXISTS mel_lga_bus_catch;

CREATE TABLE mel_lga_bus_catch AS
SELECT
  l.lga_name_2021 AS lga_name,
  SUM(p.person) AS population,
  ROUND((SUM(ST_Area(m.geom_7855)) / 1000000.0)::numeric, 2) AS area_sqkm,
  COALESCE(ROUND(AVG(r.routes_n)::numeric, 2), 0) AS avg_num_routes,
  ST_Union(m.geom_7855) AS geom
FROM ptv.lga2021 l
JOIN ptv.mb2021_mel m ON l.mb_code_2021 = m.mb_code21
JOIN ptv.mb_pop2021 p ON l.mb_code_2021 = p.mb_code_2021
LEFT JOIN (
    SELECT
      mb_code21,
      COUNT(DISTINCT route_number) AS routes_n
    FROM mb_bus_routes
    GROUP BY mb_code21
) r ON l.mb_code_2021 = r.mb_code21
GROUP BY l.lga_name_2021;

