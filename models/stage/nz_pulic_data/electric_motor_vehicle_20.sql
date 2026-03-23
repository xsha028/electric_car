with exploded as (
    select
        m.year,
        m.month_no as month,
        coalesce(s.tla, 'UNKNOWN') as tla,
        s.objectid,
        s.power_rating
    from {{ ref('electric_motor_vehicle_10') }} s
    join {{ ref('dim_month') }} m
        on (
            (m.year > s.first_nz_registration_year
             or (m.year = s.first_nz_registration_year and m.month_no >= s.first_nz_registration_month))
        )
        and m.month_start >= date_trunc('month', dateadd(year, -6, current_date))
        and m.month_start <= date_trunc('month', current_date)
),

fact_tla_monthly_vehicle_count as (
    select
        tla,
        year,
        month,
        count(distinct objectid) as vehicle_count,
        avg(coalesce(power_rating, 60)) as avg_battery_capacity_kwh
    from exploded
    group by tla, year, month
),

demand_metrics as (
    select
        tla,
        year,
        month,
        vehicle_count,
        avg_battery_capacity_kwh,

        -- Assumptions
        40 as avg_daily_km,
        0.15 as kwh_per_km,
        0.5 as public_charging_ratio,
        25 as kwh_per_session,
        30 as days_in_month,  -- fixed 30 days for every month

        -- Daily demand metrics
        vehicle_count * 40 * 0.15 * 0.5 as daily_ev_demand_kwh_public,
        (vehicle_count * 40 * 0.15 * 0.5) / 20 as daily_sessions_needed,

        -- Monthly demand metrics = daily * 30
        (vehicle_count * 40 * 0.15 * 0.5) * 30 as monthly_ev_demand_kwh_public,
        ((vehicle_count * 40 * 0.15 * 0.5) / 25) * 30 as monthly_sessions_needed

    from fact_tla_monthly_vehicle_count
)


select *
from demand_metrics
order by tla, year, month
