with stage_10 as (
    select 
        objectid,
        engine_number,
        first_nz_registration_year,
        first_nz_registration_month,
        industry_class,
        make,
        model,
        mvma_model_code,
        power_rating,
        submodel,
        tla,
        vehicle_year,
        original_country,
        transmission_type
    from 
        {{ source('nz_public_data', 'motor_vehicle_raw') }}
    where 
        motive_power = 'ELECTRIC'
)
select * from stage_10