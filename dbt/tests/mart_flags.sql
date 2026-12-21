-- Проверка: признаки подозрительных значений в витрине совпадают
-- с правилами ЛР № 3, пересчитанными по исходным полям.
select *
from {{ ref('hourly_demand') }}
where humidity_zero_flag is distinct from coalesce(humidity_pct = 0, false)
   or warm_snowfall_flag is distinct from coalesce(snowfall_cm > 0 and temperature_c >= 5, false)
   or service_closed is distinct from not functioning_day
   or is_open is distinct from not service_closed
