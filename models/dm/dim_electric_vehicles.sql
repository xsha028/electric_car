select

    {{ dbt_utils.generate_surrogate_key([
        'make',
        'model',
        'submodel',
        'mvma_model_code',
        'original_country'
    ]) }} as {{ this.table }}_key,
    make,
    model,
    submodel,
    mvma_model_code,
    original_country,
    transmission_type,
    current_timestamp()  as db_last_updated

from 
{{ ref('electric_vehicle_10') }}

