-- Проверка: в подготовленном слое не осталось критических нарушений ЛР № 3.
select *
from {{ ref('staging') }}
where observed_on is null
   or hour is null
   or rented_bike_count is null
   or temperature_c is null
   or humidity_pct is null
   or wind_speed_ms is null
   or visibility_10m is null
   or dew_point_c is null
   or solar_radiation_mj_m2 is null
   or rainfall_mm is null
   or snowfall_cm is null
   or season is null
   or holiday is null
   or functioning_day is null
   or rented_bike_count < 0
   or hour not between 0 and 23
   or (not functioning_day and rented_bike_count <> 0)
