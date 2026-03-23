with nearest_distances AS (
    SELECT
        station_id_from,
        city_district_from,
        MIN(distance_km) AS nearest_station_distance_km
    FROM  {{ ref('charging_station_distance_10') }}
    GROUP BY station_id_from, city_district_from
),
median_distance AS (
    SELECT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY nearest_station_distance_km) AS median_km
    FROM nearest_distances
),
final_check AS (
    SELECT
        n.station_id_from,
        n.city_district_from,
        n.nearest_station_distance_km,
        m.median_km,
        CASE
            WHEN upper(n.city_district_from) LIKE '%CITY%' OR upper(n.city_district_from) = 'AUCKLAND' THEN 'URBAN'
            ELSE 'NON_URBAN'
        END AS area_type,
       
CASE
    WHEN (upper(n.city_district_from) LIKE '%CITY%' OR upper(n.city_district_from) = 'AUCKLAND')
         AND n.nearest_station_distance_km < 0.3 THEN 'Too Close'
         
    WHEN (upper(n.city_district_from) LIKE '%CITY%' OR upper(n.city_district_from) = 'AUCKLAND')
         AND n.nearest_station_distance_km > 1.2 * m.median_km THEN 'Too Far'
 
    WHEN NOT (upper(n.city_district_from) LIKE '%CITY%' OR upper(n.city_district_from) = 'AUCKLAND')
         AND n.nearest_station_distance_km < 1.0 THEN 'Too Close'
 
    WHEN NOT (upper(n.city_district_from) LIKE '%CITY%' OR upper(n.city_district_from) = 'AUCKLAND')
         AND n.nearest_station_distance_km > 1.5 * m.median_km THEN 'Too Far'
            ELSE 'OK'
        END AS placement_check
    FROM nearest_distances n
    CROSS JOIN median_distance m
)
 
SELECT *
FROM final_check
ORDER BY placement_check DESC, nearest_station_distance_km DESC