select
    {{ dbt_utils.generate_surrogate_key([
        'calendar_date'
    ]) }} as {{ this.table }}_key,
*,
current_timestamp()  as db_last_updated
from 
{{ ref('date_10') }}