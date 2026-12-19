-- Витрина ЛР № 4: одна строка на час работы проката с календарными
-- и погодными признаками, подготовленными для анализа ЛР № 5 и ЛР № 7.
-- Строки не фильтруются: число строк равно подготовленному слою.
select
    s.observed_on                                        as observed_on,
    s.hour                                               as hour,
    s.rented_bike_count                                  as rented_bike_count,
    s.season                                             as season,
    s.holiday                                            as holiday,
    case
        when s.holiday = 'Holiday' then 'праздник'
        when extract(isodow from s.observed_on) in (6, 7) then 'выходной'
        else 'рабочий'
    end                                                  as day_type,
    cast(extract(month from s.observed_on) as integer)    as month,
    cast(extract(isodow from s.observed_on) as integer)   as day_of_week,
    cast(extract(week from s.observed_on) as integer)     as week_of_year,
    s.functioning_day                                    as functioning_day,
    s.service_closed                                     as service_closed,
    not s.service_closed                                 as is_open,
    s.temperature_c                                      as temperature_c,
    s.humidity_pct                                       as humidity_pct,
    s.wind_speed_ms                                      as wind_speed_ms,
    s.rainfall_mm                                        as rainfall_mm,
    s.snowfall_cm                                        as snowfall_cm,
    s.quality_humidity_zero_is_suspicious_violated        as humidity_zero_flag,
    s.quality_snowfall_requires_cold_violated             as warm_snowfall_flag
from {{ ref('staging') }} as s
