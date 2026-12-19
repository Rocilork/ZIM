-- Показатели по часу суток и доля часов группы в общем числе открытых часов.
with grouped as (
    select
        hour,
        count(*) as hours_count,
        count(*) filter (where is_open) as open_hours,
        count(*) filter (where service_closed) as closed_hours,
        sum(rented_bike_count) as rented_sum,
        avg(rented_bike_count) filter (where is_open) as avg_per_hour,
        median(rented_bike_count) filter (where is_open) as median_per_hour
    from {{ ref('analysis_base') }}
    group by hour
)
select
    *,
    100.0 * open_hours / nullif(sum(open_hours) over (), 0) as percent_of_hours
from grouped
