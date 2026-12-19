-- Одна строка на исключённую запись с перечнем всех её причин.
-- Причина и машинный идентификатор перечисляются через точку с запятой.
select
    * exclude (missing_required, negative_demand, invalid_hour, closed_with_demand,
               zero_humidity, warm_snowfall),
    concat(
        case when c.missing_required then 'required_fields_present;' else '' end,
        case when c.negative_demand then 'demand_non_negative;' else '' end,
        case when c.invalid_hour then 'hour_within_day;' else '' end,
        case when c.closed_with_demand then 'closed_service_has_no_demand;' else '' end,
        case when exists (
            select 1 from {{ ref('duplicate_keys') }} as d
            where d.observed_on = c.observed_on and d.hour = c.hour
        ) then 'unique_date_hour_key;' else '' end
    ) as quality_rule_ids,
    concat(
        case when c.missing_required then 'Не заполнено обязательное поле; ' else '' end,
        case when c.negative_demand then 'Отрицательное число аренд; ' else '' end,
        case when c.invalid_hour then 'Час вне диапазона 0-23; ' else '' end,
        case when c.closed_with_demand then 'Сервис не работал, но есть спрос; ' else '' end,
        case when exists (
            select 1 from {{ ref('duplicate_keys') }} as d
            where d.observed_on = c.observed_on and d.hour = c.hour
        ) then 'Повтор сочетания даты и часа; ' else '' end
    ) as quarantine_reason
from {{ ref('checked_rows') }} as c
where c.missing_required or c.negative_demand or c.invalid_hour or c.closed_with_demand
   or exists (
       select 1 from {{ ref('duplicate_keys') }} as d
       where d.observed_on = c.observed_on and d.hour = c.hour
   )
