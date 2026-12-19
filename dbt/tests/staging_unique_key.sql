-- Проверка: сочетание даты и часа уникально в подготовленном слое.
select observed_on, hour, count(*) as rows_count
from {{ ref('staging') }}
group by observed_on, hour
having count(*) > 1
