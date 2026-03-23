with calendar as (
    select
        year,
        month_no as month,
        month_start
    from {{ ref('dim_month') }}
    where 
        month_start >= date('2015-11-01')
        and month_start <= current_date()
),

station_data as (
    select
        city_district,
        first_operational_date,
        operative_connector_count,
        avg_kw_for_operative
    from {{ ref('charging_station_10') }}
),

expanded as (
    select
        c.year,
        c.month,
        c.month_start,
        s.city_district,
        s.operative_connector_count,
        s.avg_kw_for_operative,
        s.first_operational_date,

        -- Capacity estimates
        s.operative_connector_count * s.avg_kw_for_operative as estimated_capacity_kw,
        s.operative_connector_count * s.avg_kw_for_operative * 12 as total_daily_energy_kwh,
        s.operative_connector_count * s.avg_kw_for_operative * 12 / 20 as max_daily_sessions
    from calendar c
    cross join station_data s
    where c.month_start >= date_trunc('month', s.first_operational_date)
),

final_agg as (
    select
        year,
        month,
        city_district,
        count(*) as cumulative_station_count,
        sum(operative_connector_count) as cumulative_operative_connector_count,
        sum(estimated_capacity_kw) as total_estimated_kw_capacity,

        -- Monthly metrics
        sum(total_daily_energy_kwh) * 30 as monthly_energy_kwh,           
        sum(max_daily_sessions) * 30 as monthly_max_sessions         
    from expanded
    group by year, month, city_district
)

select 
    *,
    current_timestamp() as db_last_updated
from final_agg
order by city_district, year, month
