
/* Finding duplicates or missing information within report*/

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT DR_NO) AS unique_reports,
    COUNT(*) - COUNT(DISTINCT DR_NO)
        AS dupe_or_missing_ids,
    SUM(CASE
        WHEN "AREA NAME" IS NULL 
        THEN 1
        ELSE 0
    END) AS missing_area,
    SUM(CASE
        WHEN "Vict Age" IS NULL OR "Vict Age" <= 0
        THEN 1 ELSE 0
    END) AS unknown_age
FROM LA_crime;

/* TOP 10 MOST COMMON CRIMES IN LA 
  (and least common)*/



SELECT
    "Crm Cd Desc" AS crime_type,
    COUNT(*) AS total_crimes
FROM LA_crime
GROUP BY "Crm Cd Desc"
ORDER BY total_crimes DESC
LIMIT 10;


SELECT
    "Crm Cd Desc" AS crime_type,
    COUNT(*) AS total_crimes
FROM LA_crime
GROUP BY "Crm Cd Desc"
ORDER BY total_crimes ASC
LIMIT 10;


/* Areas in LA with the most violence*/
  
  
 /* (I did use AI to help me make another table as i dont 
  think we went too deep into that*/


CREATE TABLE IF NOT EXISTS areas (
    area_id INTEGER PRIMARY KEY,
    area_name TEXT NOT NULL
);


INSERT OR IGNORE INTO areas (area_id, area_name)
SELECT DISTINCT AREA, "AREA NAME"
FROM LA_crime
WHERE AREA IS NOT NULL
    AND "AREA NAME" IS NOT NULL;

SELECT * 
FROM areas;

/*main important code*/
SELECT
    a.area_name,
    COUNT(c.DR_NO) AS total_crimes
FROM areas a
INNER JOIN LA_crime c
    ON a.area_id = c.AREA
GROUP BY a.area_id, a.area_name
ORDER BY total_crimes DESC
LIMIT 10;


/*crime committed per year*/


SELECT
    SUBSTR("DATE OCC", 1, 4) AS crime_year,
    COUNT(*) AS total_crimes
FROM LA_crime
GROUP BY crime_year
ORDER BY crime_year;


/*AVG age of the victim for then top 10 most committed crimes*/

SELECT
    "Crm Cd Desc" AS crime_type,
    COUNT(*) AS known_age_records,
    ROUND(AVG("Vict Age"), 2) AS average_age
FROM LA_crime
WHERE "Vict Age" BETWEEN 1 AND 100
GROUP BY "Crm Cd Desc"
HAVING COUNT(*) >= 1000
ORDER BY known_age_records DESC
LIMIT 10;




/*What time of date are the crimes being committed?*/


SELECT
    CASE
        WHEN CAST("TIME OCC" AS INTEGER) < 400 THEN 'Graveyard'
        WHEN CAST("TIME OCC" AS INTEGER) < 800 THEN 'Early Morning'
        WHEN CAST("TIME OCC" AS INTEGER) < 1200 THEN 'Morning'
        WHEN CAST("TIME OCC" AS INTEGER) < 1600 THEN 'Afternoon'
        WHEN CAST("TIME OCC" AS INTEGER) < 2000 THEN 'Curfew'
        ELSE 'Night'
    END AS time_period,
    COUNT(*) AS total_crimes
FROM LA_crime
WHERE "TIME OCC" IS NOT NULL
GROUP BY time_period
ORDER BY total_crimes DESC;


/* Most common crimes in the area with the most reports */

SELECT
    "AREA NAME",
    "Crm Cd Desc" AS crime_type,
    COUNT(*) AS total_crimes
FROM LA_crime
WHERE AREA = (
    SELECT AREA
    FROM LA_crime
    GROUP BY AREA
    ORDER BY COUNT(*) DESC
    LIMIT 1
)
GROUP BY "AREA NAME", "Crm Cd Desc"
ORDER BY total_crimes DESC
LIMIT 10;