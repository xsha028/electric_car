select
--Dim Key columns
from_station.dim_charging_station_key as dim_charging_station_key_from,
to_station.dim_charging_station_key as dim_charging_station_key_to,

--Primary Key columns
station_id_from,
station_id_to,

--other columns
distance_km,
current_timestamp()  as db_last_updated

from
 {{ ref('charging_station_distance_10') }}

left join
 {{ ref('dim_charging_station') }} as from_station
on
charging_station_distance_10.station_id_from = from_station.station_id

left join
 {{ ref('dim_charging_station') }} as to_station
on
charging_station_distance_10.station_id_to = to_station.station_id