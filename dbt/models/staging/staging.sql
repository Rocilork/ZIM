-- Записи, прошедшие критические правила ЛР № 3.
-- Подозрительные значения (нулевая влажность, снег при тёплой температуре)
-- не исключаются: они остаются в слое и помечаются признаками.
select
    * exclude (missing_required, negative_demand, invalid_hour, closed_with_demand,
               zero_humidity, warm_snowfall),
    not c.functioning_day as service_closed,
    c.zero_humidity as quality_humidity_zero_is_suspicious_violated,
    c.warm_snowfall as quality_snowfall_requires_cold_violated
from {{ ref('checked_rows') }} as c
where not (c.missing_required or c.negative_demand or c.invalid_hour or c.closed_with_demand)
  and not exists (
      select 1 from {{ ref('duplicate_keys') }} as d
      where d.observed_on = c.observed_on and d.hour = c.hour
  )
