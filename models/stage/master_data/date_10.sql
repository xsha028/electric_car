with 
stage_10 as (
  select
    dateadd(day, seq4(), to_date('1950-01-01')) as calendar_date
  from 
    table(generator(rowcount => 29220))  -- ~80 years
),
stage_20 as (
  select
    calendar_date,

    -- Day
    case when calendar_date = dateadd(day, -1, current_date()) then 'Yes' else 'No' end as prev_day,
    case when calendar_date = dateadd(day, 1, current_date()) then 'Yes' else 'No' end as next_day,

    -- Week
    to_char(calendar_date, 'DY') as day_in_week,
    date_part('DOW', calendar_date) + 1 as day_in_week_no,
    date_part('WEEK', calendar_date) as week_no,

    -- Month
    month(calendar_date) as month_no,
    to_char(calendar_date, 'MON') as month_name,
    dayofmonth(calendar_date) as day_in_month,

    -- Year
    cast(to_char(calendar_date, 'YYYYMM') as int) as year_month_no,
    dayofyear(calendar_date) as day_in_year,
    year(calendar_date) as year

  from stage_10
),

stage_30 as (
  select
    *,
   
    case day_in_week
      when 'MON' then calendar_date
      when 'TUE' then dateadd(day, -1, calendar_date)
      when 'WED' then dateadd(day, -2, calendar_date)
      when 'THU' then dateadd(day, -3, calendar_date)
      when 'FRI' then dateadd(day, -4, calendar_date)
      when 'SAT' then dateadd(day, -5, calendar_date)
      when 'SUN' then dateadd(day, -6, calendar_date)
    end as week_start,

    case day_in_week
      when 'MON' then dateadd(day, 6, calendar_date)
      when 'TUE' then dateadd(day, 5, calendar_date)
      when 'WED' then dateadd(day, 4, calendar_date)
      when 'THU' then dateadd(day, 3, calendar_date)
      when 'FRI' then dateadd(day, 2, calendar_date)
      when 'SAT' then dateadd(day, 1, calendar_date)
      when 'SUN' then calendar_date
    end as week_end,

    case when day_in_week_no not in (6, 7) then 'Yes' else 'No' end as is_weekday,
    case when day_in_week_no in (6, 7) then 'Yes' else 'No' end as is_weekend,

    -- Month
    date_trunc('month', calendar_date) as month_start,
    last_day(calendar_date) as month_end,

    -- Fiscal Month/Year
    month(add_months(calendar_date, 9)) as fiscal_period,
    case when month_no between 4 and 12 then year + 1 else year end as fiscal_year

  from stage_20
)

select * from stage_30
