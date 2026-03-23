select
--Dim Key columns
dim_charging_station.dim_charging_station_key as dim_charging_station_key,

--Primary Key columns
station_id_from as station_id,

--other columns
city_district_from as city_district,
nearest_station_distance_km,
median_km,
area_type,
placement_check,
current_timestamp()  as db_last_updated

from
 {{ ref('charging_station_distance_20') }}

left join
 {{ ref('dim_charging_station') }} 
on
charging_station_distance_20.station_id_from = dim_charging_station.station_id

