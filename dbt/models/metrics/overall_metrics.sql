-- Итоги по всему периоду. Средние считаются по часам с работавшим сервисом,
-- поэтому рядом приведены значения и с закрытыми часами.
select
    count(*) as hours_count,
    count(*) filter (where is_open) as open_hours,
    count(*) filter (where service_closed) as closed_hours,
    sum(rented_bike_count) as rented_sum,
    avg(rented_bike_count) filter (where is_open) as avg_per_hour,
    median(rented_bike_count) filter (where is_open) as median_per_hour,
    avg(rented_bike_count) as avg_including_closed,
    median(rented_bike_count) as median_including_closed
from {{ ref('analysis_base') }}
