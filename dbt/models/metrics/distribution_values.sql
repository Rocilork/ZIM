-- Отдельные значения спроса для гистограммы ЛР № 7.
-- Ограничение ЛР № 5: только часы с работавшим сервисом.
select observed_on, hour, day_type, rented_bike_count
from {{ ref('analysis_base') }}
where is_open
