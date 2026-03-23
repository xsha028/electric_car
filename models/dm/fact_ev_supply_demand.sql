select
--Dim Key columns
dim_month.dim_month_key,

--Primary Key columns
charging_station_electric_car_supply_demand_10.year,
charging_station_electric_car_supply_demand_10.month,
city_district,

--other columns
monthly_energy_kwh as charging_station_supply_kwh,
monthly_max_sessions as charging_station_supply_session,
monthly_ev_demand_kwh_public as ev_demand_kwh,
monthly_sessions_needed as ev_demand_session,
current_timestamp()  as db_last_updated

from
 {{ ref('charging_station_electric_car_supply_demand_10') }}

left join
 {{ ref('dim_month') }} 
on
charging_station_electric_car_supply_demand_10.year = dim_month.year
and
charging_station_electric_car_supply_demand_10.month = dim_month.month_no