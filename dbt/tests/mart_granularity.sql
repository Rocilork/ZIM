-- Проверка: витрина ЛР № 4 сохраняет все строки подготовленного слоя,
-- то есть преобразование не добавляет и не теряет наблюдения.
select *
from (
    select
        (select count(*) from {{ ref('staging') }}) as staging_rows,
        (select count(*) from {{ ref('hourly_demand') }}) as mart_rows
)
where staging_rows <> mart_rows
