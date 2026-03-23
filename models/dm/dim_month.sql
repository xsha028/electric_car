
select 
    {{ dbt_utils.generate_surrogate_key([
        'month_start'
    ]) }} as {{ this.table }}_key,
    month_start,
    month_end,
    month_no,
    month_name,
    year_month_no,
    year,
    fiscal_year,
    fiscal_period,
    db_last_updated

from {{ ref('dim_date') }}   
where day_in_month=1