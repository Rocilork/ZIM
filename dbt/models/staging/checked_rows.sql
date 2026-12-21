{{ config(materialized='ephemeral') }}

-- Одна строка на исходную запись с признаками нарушений правил ЛР № 3.
-- Признаки нужны и подготовленному слою, и карантину, поэтому рассчитываются один раз.
select
    *,
    observed_on is null or hour is null or rented_bike_count is null
        or temperature_c is null or humidity_pct is null or wind_speed_ms is null
        or visibility_10m is null or dew_point_c is null
        or solar_radiation_mj_m2 is null or rainfall_mm is null
        or snowfall_cm is null or season is null or holiday is null
        or functioning_day is null as missing_required,
    coalesce(rented_bike_count < 0, false) as negative_demand,
    coalesce(hour not between 0 and 23, false) as invalid_hour,
    coalesce(not functioning_day and rented_bike_count <> 0, false) as closed_with_demand,
    coalesce(humidity_pct = 0, false) as zero_humidity,
    coalesce(snowfall_cm > 0 and temperature_c >= 5, false) as warm_snowfall
from {{ source('raw', 'seoul_bike') }}
