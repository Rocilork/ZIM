-- Пары «температура - спрос» для диаграммы связи ЛР № 7.
-- Ограничение ЛР № 5 перенесено: часы с работавшим сервисом и без
-- подозрительного снега при тёплой температуре.
select observed_on, hour, day_type, temperature_c, rented_bike_count
from {{ ref('analysis_base') }}
where is_open
  and not warm_snowfall_flag
