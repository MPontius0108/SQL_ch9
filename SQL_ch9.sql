-- Use a window function to add columns showing:
-- The maximum population (max_pop) for each county.
SELECT county,
	population,
	year,
	MAX(population) OVER(PARTITION BY county) AS county_max
FROM population;

----------------------------------WITH YEAR-------------------------------------------

WITH RankedPopulations AS (
    SELECT
        county,
        population,
        year,
        ROW_NUMBER() OVER (PARTITION BY county ORDER BY population DESC) AS rn
    FROM
        population
)
SELECT
    county,
    population,
    year,
    (SELECT year FROM RankedPopulations rp2 WHERE rp2.county = rp.county AND rp2.rn = 1) AS max_population_year
FROM
    RankedPopulations rp
ORDER BY county, year ASC;

-- The minimum population (min_pop) for each county.
SELECT county,
	population,
	year,
	MIN(population) OVER (PARTITION BY county) county_min
FROM population;

-- Rank counties from largest to smallest population for each year.
SELECT year,
	population,
	county,
	RANK() OVER(PARTITION BY year ORDER BY population DESC)
FROM population;

-- Use the unemployment table:
-- Calculate the rolling 12-month average unemployment rate using the unemployment table.
-- Include the current month and the preceding 11 months.
-- Hint: Reference two columns in the ORDER BY argument (county and period).
SELECT *,
	ROUND(AVG(value) OVER(
	PARTITION BY county
	ORDER BY year, period
	ROWS BETWEEN 11 PRECEDING AND CURRENT ROW), 2) AS "12mo_m.a."
FROM unemployment
ORDER BY county, year, period;

