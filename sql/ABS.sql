-- ================================
-- DROP TABLES IF THEY ALREADY EXIST (ABS tables)
-- ================================
DROP TABLE IF EXISTS ptv.mb_pop2021;
DROP TABLE IF EXISTS ptv.lga2021;
DROP TABLE IF EXISTS ptv.sal2021;


-- ========================
-- MB_POP2021 TABLE + IMPORT
-- ========================
CREATE TABLE ptv.mb_pop2021 (
    mb_code_2021 TEXT,
    mb_category_name_2021 TEXT,
    area_albers_sqkm DOUBLE PRECISION,
    dwelling INTEGER,
    person INTEGER,
    state INTEGER
);

COPY ptv.mb_pop2021
FROM '/home/data/mb_pop2021.csv'
WITH (
    FORMAT csv,
    HEADER true,
    DELIMITER ',',
    NULL ''
);

-- ========================
-- LGA2021 TABLE + IMPORT
-- ========================
CREATE TABLE ptv.lga2021 (
    mb_code_2021 TEXT,
    lga_code_2021 TEXT,
    lga_name_2021 TEXT,
    state_code_2021 TEXT,
    state_name_2021 TEXT,
    aus_code_2021 TEXT,
    aus_name_2021 TEXT,
    area_albers_sqkm DOUBLE PRECISION,
    asgs_loci_uri_2021 TEXT
);

COPY ptv.lga2021
FROM '/home/data/lga2021.csv'
WITH (
    FORMAT csv,
    HEADER true,
    DELIMITER ',',
    NULL ''
);

-- ========================
-- SAL2021 TABLE + IMPORT
-- ========================
CREATE TABLE ptv.sal2021 (
    mb_code_2021 TEXT,
    sal_code_2021 TEXT,
    sal_name_2021 TEXT,
    state_code_2021 TEXT,
    state_name_2021 TEXT,
    aus_code_2021 TEXT,
    aus_name_2021 TEXT,
    area_albers_sqkm DOUBLE PRECISION,
    asgs_loci_uri_2021 TEXT
);

COPY ptv.sal2021
FROM '/home/data/sal2021.csv'
WITH (
    FORMAT csv,
    HEADER true,
    DELIMITER ',',
    NULL ''
);
