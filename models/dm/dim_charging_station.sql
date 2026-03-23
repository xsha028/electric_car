select
    {{ dbt_utils.generate_surrogate_key([
        'station_id'
    ]) }} as {{ this.table }}_key,
    station_id,
    station_name,
    station_address,
    latitude,
    longitude,
    operator,
    owner,
    car_park_count,
    connectors,
    current_type,
    first_operational_date,
    has_carpark_cost,
    has_charging_cost,
    has_tourist_attraction,
    is_24_hours,
    max_time_limit,
    connector_count,
    global_id,
    city_district,
    avg_kw_for_operative,
    operative_connector_count,
    current_timestamp()  as db_last_updated

from 
{{ ref('charging_station_10') }}