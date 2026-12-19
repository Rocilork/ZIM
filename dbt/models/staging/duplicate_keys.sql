-- Ключи, встречающиеся в снимке более одного раза. Вынесены отдельной моделью,
-- потому что проверка уникальности нужна и подготовленному слою, и карантину.
select observed_on, hour
from {{ source('raw', 'seoul_bike') }}
group by observed_on, hour
having count(*) > 1
