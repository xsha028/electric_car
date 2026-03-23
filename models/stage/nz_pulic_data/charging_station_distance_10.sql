WITH distances AS (
    SELECT
        s1.station_id AS station_id_from,
        s1.city_district AS city_district_from,
        s2.station_id AS station_id_to,
        6371 * 2 * ASIN(
            SQRT(
                POWER(SIN(RADIANS((s2.latitude - s1.latitude) / 2)), 2) +
                COS(RADIANS(s1.latitude)) * COS(RADIANS(s2.latitude)) *
                POWER(SIN(RADIANS((s2.longitude - s1.longitude) / 2)), 2)
            )
        ) AS distance_km
    FROM {{ ref('charging_station_10') }} s1
    JOIN {{ ref('charging_station_10') }} s2
        ON s1.station_id <> s2.station_id
)
select * from distances