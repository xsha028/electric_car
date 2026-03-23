with stage_10 as (
  select distinct
    make,
    model,
    submodel,
    mvma_model_code,
    original_country,
    transmission_type
  from 
    {{ ref('electric_motor_vehicle_10') }}
)

select * from stage_10
