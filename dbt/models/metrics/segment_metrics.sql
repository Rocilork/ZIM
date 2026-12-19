-- Уточняющая группировка по типу дня и часу суток.
-- Доля считается внутри своего типа дня, а не по всему периоду.
with grouped as (
    select
        day_type,
        hour,
        count(*) as hours_count,
        count(*) filter (where is_open) as open_hours,
        count(*) filter (where service_closed) as closed_hours,
        sum(rented_bike_count) as rented_sum,
        avg(rented_bike_count) filter (where is_open) as avg_per_hour,
        median(rented_bike_count) filter (where is_open) as median_per_hour
    from {{ ref('analysis_base') }}
    group by day_type, hour
)
select
    *,
    100.0 * open_hours / nullif(sum(open_hours) over (partition by day_type), 0)
        as percent_within_day_type
from grouped
