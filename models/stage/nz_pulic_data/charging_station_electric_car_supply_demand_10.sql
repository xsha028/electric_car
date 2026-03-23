select 
charging_station_20.year,
charging_station_20.month,
charging_station_20.city_district,
charging_station_20.monthly_energy_kwh,
charging_station_20.monthly_max_sessions,
electric_motor_vehicle_20.monthly_ev_demand_kwh_public,
electric_motor_vehicle_20.monthly_sessions_needed

from
{{ ref('charging_station_20') }}

left join 
{{ ref('electric_motor_vehicle_20') }}
on
charging_station_20.year = electric_motor_vehicle_20.year 
and 
charging_station_20.month = electric_motor_vehicle_20.month
and
charging_station_20.city_district = electric_motor_vehicle_20.tla