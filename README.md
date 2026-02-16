# SQL Spatial Data Analysis – Public Transport & Demographic Study

This project explores public transport accessibility and demographic distribution using SQL-based data processing and spatial analysis.

The work combines relational database queries with spatial catchment logic to analyse transport coverage and population metrics.

---

## Project Overview

The project was structured across multiple analytical stages:

- Importing and restoring transport datasets (GTFS)
- Processing Australian Bureau of Statistics (ABS) data
- Cleaning and transforming datasets
- Performing spatial catchment analysis
- Optimising query performance
- Calculating per-capita and area-based metrics

All analysis was performed using SQL against a structured database environment.

---

## Key Components

### Data Restoration & Preparation

- GTFS transport data restoration
- ABS demographic data integration
- Data cleaning and transformation scripts

Files:

- `ABS.sql`
- `GTFS.sql`
- `Data Processing.sql`

---

### Spatial & Catchment Analysis

Queries designed to analyse transport accessibility within Local Government Areas (LGA):

- Bus catchment coverage
- Train and tram service accessibility
- Per-capita transport availability
- Square kilometre density analysis

Files:

- `LGA_Bus_Catchment.sql`
- `Train_Tram_Sal_Catch.sql`
- `Per_Capita_Sqkm.sql`

---

### Query Optimisation

Performance comparison and optimisation of database queries, including:

- Query restructuring
- Execution analysis
- Efficiency improvements

Files:

- `optimization_analysis.sql`
- `validation_queries.sql`

---

## Database Concepts Demonstrated

- Complex SQL querying
- JOIN operations across multiple datasets
- Aggregation and grouping
- Spatial data logic (catchment analysis)
- Performance optimisation
- Data normalisation
- Query validation

---

## Project Structure

```
sql/
    ABS.sql
    GTFS.sql
    Data Processing.sql
    LGA_Bus_Catchment.sql
    Train_Tram_Sal_Catch.sql
    Per_Capita_Sqkm.sql
    optimization_analysis.sql
    validation_queries.sql

screenshots/
    ptvdb - ptv.png
    ptvdb - ptv2.png
    ptvdb - ptv3.png
```

---

## What This Project Demonstrates

- Ability to work with real-world transport and demographic datasets
- Data transformation and restoration workflows
- Analytical SQL query design
- Performance optimisation techniques
- Spatial data reasoning within relational databases

---

## Potential Extensions

- Integration with PostGIS for advanced spatial indexing
- Visualisation layer using Python or BI tools
- Automated performance benchmarking
- Dashboard-based reporting
