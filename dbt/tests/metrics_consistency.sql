-- Проверка: общие метрики согласованы с почасовой группировкой.
-- Сумма часов, открытых часов и спроса должна совпадать.
select *
from (
    select
        o.hours_count as overall_hours,
        h.hours_count as grouped_hours,
        o.open_hours as overall_open,
        h.open_hours as grouped_open,
        o.rented_sum as overall_rented,
        h.rented_sum as grouped_rented
    from {{ ref('overall_metrics') }} as o
    cross join (
        select
            sum(hours_count) as hours_count,
            sum(open_hours) as open_hours,
            sum(rented_sum) as rented_sum
        from {{ ref('hourly_metrics') }}
    ) as h
)
where overall_hours <> grouped_hours
   or overall_open <> grouped_open
   or overall_rented <> grouped_rented
