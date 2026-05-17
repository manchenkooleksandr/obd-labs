# Лабораторна робота №4

**Студент:** Манченко Олександр Віталійович  
**Група:** ІО-41  
**Тема:** Аналітичні SQL-запити. OLAP

## Предметна область

Система обліку замовлень сервісного центру з ремонту електронної техніки.

## Короткий опис роботи

Для PostgreSQL-схеми сервісного центру підготовлено аналітичні SQL-запити для отримання зведеної інформації про заявки, послуги, запчастини, платежі, клієнтів і працівників. Запити орієнтовані на підрахунок підсумкових показників, групування даних, об’єднання таблиць і порівняння значень через підзапити.

## Підготовка бази даних до аналітичних запитів

Перед виконанням лабораторної роботи потрібно послідовно запустити:

1. `schema.sql` з лабораторної роботи №2;
2. `seed.sql` з лабораторної роботи №2;
3. `olap_queries.sql` з лабораторної роботи №4.

`schema.sql` створює структуру бази та обмеження цілісності. `seed.sql` додає початкові дані для клієнтів, пристроїв, заявок, послуг, запчастин і платежів. `olap_queries.sql` виконує аналітичні `SELECT`-запити без зміни даних.

## Агрегаційні запити

Агрегаційні запити з `olap_queries.sql` використовують `COUNT`, `SUM`, `AVG`, `MIN` та `MAX` для отримання підсумкових характеристик даних.

- Запит загальної кількості заявок використовує таблицю `repair_orders` і обчислює число всіх зареєстрованих заявок через `COUNT(*)`.
- Запит кількості заявок за статусами використовує `repair_orders` і підраховує число заявок для кожного значення `status`.
- Запит загальної суми платежів використовує таблицю `payments` і обчислює суму всіх оплат через `SUM(amount)`.
- Запит середньої вартості ремонтних послуг використовує таблицю `repair_services` і обчислює `AVG(base_price)`.
- Запит мінімальної та максимальної ціни запчастин використовує таблицю `spare_parts` і застосовує `MIN(unit_price)` та `MAX(unit_price)`.
- Запит кількості пристроїв за типами використовує таблицю `devices` і показує, скільки пристроїв кожного типу зберігається в базі.

## Групування та HAVING

Запити з `GROUP BY` та `HAVING` формують групи рядків і дозволяють фільтрувати вже агреговані результати.

- Запит підрахунку заявок за статусами групує дані за полем `status` і обчислює кількість заявок у кожній групі.
- Запит суми платежів по кожній заявці групує записи за `order_id` і обчислює `SUM(amount)` для кожної заявки.
- Запит по категоріях послуг групує записи за `category_name`, рахує сумарну вартість послуг у категорії та через `HAVING` залишає лише категорії з сумою вище заданого порога.
- Запит по працівниках групує дані за іменем працівника, рахує кількість заявок і через `HAVING` залишає лише тих працівників, у яких заявок більше однієї.

## JOIN-запити

JOIN-запити використовуються для побудови розширеного аналітичного перегляду на основі кількох таблиць.

- `INNER JOIN` об’єднує `repair_orders`, `clients`, `devices` та `employees` і показує, хто подав заявку, який пристрій ремонтується, хто відповідальний за виконання та який статус заявки.
- `LEFT JOIN` об’єднує `repair_orders` і `payments`, тому дозволяє побачити всі заявки, включно з тими, для яких оплата ще відсутня.
- `FULL JOIN` об’єднує `repair_services` та `order_services` і показує послуги разом із їх використанням у заявках, включно з потенційними випадками, коли послуга ще не була додана до жодної заявки.

## Багатотаблична агрегація

Багатотабличні аналітичні запити поєднують кілька таблиць і рахують підсумкові показники на різних рівнях.

- Запит по заявках рахує окремо загальну вартість послуг і загальну вартість використаних запчастин для кожної заявки.
- Запит по клієнтах обчислює суму оплат по кожному клієнту з урахуванням усіх його заявок.
- Запит по працівниках рахує кількість заявок і загальну суму оплат, пов’язаних із заявками кожного працівника.
- Запит по категоріях послуг визначає виручку за категоріями ремонтних послуг на основі фактичної вартості виконаних робіт у заявках.

## Запити з підзапитами

У роботі використано кілька запитів з підзапитами у `WHERE`, `HAVING` та вкладених вибірках.

- Запит для пошуку заявок із сумою оплат вище середньої використовує підзапит у `HAVING`, який обчислює середню суму оплат по заявках.
- Запит для пошуку клієнтів із хоча б однією завершеною заявкою використовує підзапит у `WHERE EXISTS`, який перевіряє наявність пов’язаного завершеного ремонту.
- Запит для пошуку послуг дорожчих за середню ціну використовує підзапит у `WHERE`, що повертає `AVG(base_price)` по таблиці `repair_services`.
- Запит для пошуку запчастин, які використовувалися у заявках, використовує підзапит у `IN`.
- Запит для пошуку заявок із кількістю послуг більшою за середнє значення використовує вкладений підзапит із попереднім агрегуванням по `order_services`.

## SQL-скрипт аналітичних запитів

```sql
-- Агрегаційні запити

-- Загальна кількість заявок.
SELECT COUNT(*) AS total_orders
FROM repair_orders;

-- Кількість заявок за статусами.
SELECT status, COUNT(*) AS order_count
FROM repair_orders
GROUP BY status
ORDER BY status;

-- Загальна сума платежів.
SELECT SUM(amount) AS total_paid_amount
FROM payments;

-- Середня вартість ремонтних послуг.
SELECT AVG(base_price) AS average_service_price
FROM repair_services;

-- Мінімальна і максимальна ціна запчастин.
SELECT
    MIN(unit_price) AS min_part_price,
    MAX(unit_price) AS max_part_price
FROM spare_parts;

-- Кількість пристроїв за типами.
SELECT device_type, COUNT(*) AS device_count
FROM devices
GROUP BY device_type
ORDER BY device_type;

-- GROUP BY та HAVING

-- Підрахунок заявок за статусами.
SELECT status, COUNT(*) AS order_count
FROM repair_orders
GROUP BY status
HAVING COUNT(*) >= 1
ORDER BY order_count DESC, status;

-- Сума платежів по кожній заявці.
SELECT order_id, SUM(amount) AS total_paid_amount
FROM payments
GROUP BY order_id
HAVING SUM(amount) > 0
ORDER BY order_id;

-- Категорії послуг із сумарною вартістю вище заданого порога.
SELECT
    sc.category_name,
    SUM(rs.base_price) AS total_category_service_price
FROM service_categories sc
JOIN repair_services rs ON rs.category_id = sc.category_id
GROUP BY sc.category_name
HAVING SUM(rs.base_price) > 1000.00
ORDER BY total_category_service_price DESC;

-- Працівники з кількістю заявок більше однієї.
SELECT
    e.full_name AS employee_name,
    COUNT(ro.order_id) AS order_count
FROM employees e
JOIN repair_orders ro ON ro.employee_id = e.employee_id
GROUP BY e.full_name
HAVING COUNT(ro.order_id) > 1
ORDER BY order_count DESC, employee_name;

-- JOIN-запити

-- INNER JOIN для заявок, клієнтів, пристроїв і працівників.
SELECT
    ro.order_id,
    c.full_name AS client_name,
    d.device_type,
    d.brand,
    d.model,
    e.full_name AS employee_name,
    ro.status
FROM repair_orders ro
JOIN clients c ON c.client_id = ro.client_id
JOIN devices d ON d.device_id = ro.device_id
JOIN employees e ON e.employee_id = ro.employee_id
ORDER BY ro.order_id;

-- LEFT JOIN для всіх заявок і пов’язаних платежів.
SELECT
    ro.order_id,
    ro.status,
    p.payment_id,
    p.amount,
    p.payment_status
FROM repair_orders ro
LEFT JOIN payments p ON p.order_id = ro.order_id
ORDER BY ro.order_id, p.payment_date;

-- FULL JOIN для послуг і їх використання в заявках.
SELECT
    rs.service_name,
    os.order_id,
    os.quantity,
    os.actual_price
FROM repair_services rs
FULL JOIN order_services os ON os.service_id = rs.service_id
ORDER BY rs.service_name, os.order_id;

-- Багатотаблична агрегація

-- Загальна вартість послуг і запчастин по кожній заявці.
SELECT
    ro.order_id,
    COALESCE(svc.total_service_amount, 0) AS total_service_amount,
    COALESCE(prt.total_parts_amount, 0) AS total_parts_amount
FROM repair_orders ro
LEFT JOIN (
    SELECT order_id, SUM(quantity * actual_price) AS total_service_amount
    FROM order_services
    GROUP BY order_id
) svc ON svc.order_id = ro.order_id
LEFT JOIN (
    SELECT order_id, SUM(quantity * actual_price) AS total_parts_amount
    FROM order_parts
    GROUP BY order_id
) prt ON prt.order_id = ro.order_id
ORDER BY ro.order_id;

-- Сума платежів по кожному клієнту.
SELECT
    c.full_name AS client_name,
    COALESCE(SUM(p.amount), 0) AS total_paid_amount
FROM clients c
LEFT JOIN repair_orders ro ON ro.client_id = c.client_id
LEFT JOIN payments p ON p.order_id = ro.order_id
GROUP BY c.full_name
ORDER BY total_paid_amount DESC, client_name;

-- Кількість заявок і сума оплат по працівниках.
SELECT
    e.full_name AS employee_name,
    COUNT(DISTINCT ro.order_id) AS order_count,
    COALESCE(SUM(p.amount), 0) AS total_paid_amount
FROM employees e
LEFT JOIN repair_orders ro ON ro.employee_id = e.employee_id
LEFT JOIN payments p ON p.order_id = ro.order_id
GROUP BY e.full_name
ORDER BY order_count DESC, total_paid_amount DESC, employee_name;

-- Виручка за категоріями ремонтних послуг.
SELECT
    sc.category_name,
    SUM(os.quantity * os.actual_price) AS category_revenue
FROM service_categories sc
JOIN repair_services rs ON rs.category_id = sc.category_id
JOIN order_services os ON os.service_id = rs.service_id
GROUP BY sc.category_name
ORDER BY category_revenue DESC;

-- Запити з підзапитами

-- Заявки з сумою оплат вище середньої суми оплат по заявках.
SELECT
    p.order_id,
    SUM(p.amount) AS total_paid_amount
FROM payments p
GROUP BY p.order_id
HAVING SUM(p.amount) > (
    SELECT AVG(order_payment_sum)
    FROM (
        SELECT SUM(amount) AS order_payment_sum
        FROM payments
        GROUP BY order_id
    ) payment_totals
)
ORDER BY total_paid_amount DESC;

-- Клієнти, у яких є хоча б одна завершена заявка.
SELECT
    c.client_id,
    c.full_name AS client_name,
    c.email
FROM clients c
WHERE EXISTS (
    SELECT 1
    FROM repair_orders ro
    WHERE ro.client_id = c.client_id
      AND ro.status = 'completed'
)
ORDER BY client_name;

-- Послуги, ціна яких вища за середню ціну послуг.
SELECT
    service_id,
    service_name,
    base_price
FROM repair_services
WHERE base_price > (
    SELECT AVG(base_price)
    FROM repair_services
)
ORDER BY base_price DESC;

-- Запчастини, які використовувалися в заявках.
SELECT
    part_id,
    part_name,
    unit_price
FROM spare_parts
WHERE part_id IN (
    SELECT DISTINCT part_id
    FROM order_parts
)
ORDER BY part_name;

-- Заявки з кількістю послуг більшою за середнє значення.
SELECT
    os.order_id,
    COUNT(*) AS service_count
FROM order_services os
GROUP BY os.order_id
HAVING COUNT(*) > (
    SELECT AVG(service_count)
    FROM (
        SELECT COUNT(*) AS service_count
        FROM order_services
        GROUP BY order_id
    ) order_service_counts
)
ORDER BY service_count DESC, os.order_id;

-- Підсумкові аналітичні запити

-- Загальна сума розрахованої вартості заявок і оплат по статусах.
SELECT
    ro.status,
    COUNT(ro.order_id) AS order_count,
    COALESCE(SUM(COALESCE(svc.total_service_amount, 0) + COALESCE(prt.total_parts_amount, 0)), 0) AS calculated_total_amount,
    COALESCE(SUM(pay.total_paid_amount), 0) AS total_paid_amount
FROM repair_orders ro
LEFT JOIN (
    SELECT order_id, SUM(quantity * actual_price) AS total_service_amount
    FROM order_services
    GROUP BY order_id
) svc ON svc.order_id = ro.order_id
LEFT JOIN (
    SELECT order_id, SUM(quantity * actual_price) AS total_parts_amount
    FROM order_parts
    GROUP BY order_id
) prt ON prt.order_id = ro.order_id
LEFT JOIN (
    SELECT order_id, SUM(amount) AS total_paid_amount
    FROM payments
    GROUP BY order_id
) pay ON pay.order_id = ro.order_id
GROUP BY ro.status
ORDER BY ro.status;

-- Комплексний аналітичний запит по кожній заявці.
SELECT
    ro.order_id,
    c.full_name AS client_name,
    CONCAT(d.brand, ' ', d.model) AS device,
    e.full_name AS employee_name,
    ro.status,
    COALESCE(svc.total_services_amount, 0) AS total_services_amount,
    COALESCE(prt.total_parts_amount, 0) AS total_parts_amount,
    COALESCE(pay.total_paid_amount, 0) AS total_paid_amount,
    COALESCE(svc.total_services_amount, 0) + COALESCE(prt.total_parts_amount, 0) AS calculated_order_total
FROM repair_orders ro
JOIN clients c ON c.client_id = ro.client_id
JOIN devices d ON d.device_id = ro.device_id
JOIN employees e ON e.employee_id = ro.employee_id
LEFT JOIN (
    SELECT order_id, SUM(quantity * actual_price) AS total_services_amount
    FROM order_services
    GROUP BY order_id
) svc ON svc.order_id = ro.order_id
LEFT JOIN (
    SELECT order_id, SUM(quantity * actual_price) AS total_parts_amount
    FROM order_parts
    GROUP BY order_id
) prt ON prt.order_id = ro.order_id
LEFT JOIN (
    SELECT order_id, SUM(amount) AS total_paid_amount
    FROM payments
    GROUP BY order_id
) pay ON pay.order_id = ro.order_id
ORDER BY ro.order_id;
```

## Перевірка виконання запитів

- Агрегаційні запити повертають підсумкові значення для заявок, платежів, послуг, запчастин і пристроїв.
- `GROUP BY` формує групи за статусами, категоріями, працівниками або клієнтами.
- `HAVING` відфільтровує групи за вже обчисленими агрегованими умовами.
- `JOIN`-запити коректно об’єднують дані з кількох таблиць для розширеного перегляду.
- Підзапити дозволяють порівнювати записи із середніми значеннями або вибирати пов’язані записи за додатковими умовами.
- Фінальний комплексний запит показує аналітичний підсумок по кожній заявці з окремими сумами послуг, запчастин і оплат.

## Скріншоти перевірки роботи

![Агрегаційні показники сервісного центру](assets/olap_service_center_aggregates.png)

Агрегаційні запити обчислюють кількість заявок, суму платежів, середню вартість послуг, а також мінімальні та максимальні значення у довідниках.

![Групування заявок та фінансових показників](assets/olap_grouped_repair_metrics.png)

GROUP BY та HAVING формують зведені показники за статусами заявок, категоріями послуг, клієнтами або працівниками.

![Аналітичні JOIN-запити](assets/olap_joined_business_view.png)

JOIN-запити об’єднують заявки, клієнтів, пристрої, працівників, платежі, послуги та запчастини для отримання розширеного аналітичного перегляду.

![Підзапити для порівняльного аналізу](assets/olap_subquery_comparisons.png)

Підзапити використовуються для вибору заявок, послуг або клієнтів за умовами, що залежать від середніх чи підсумкових значень.

![Підсумкова аналітика по заявках](assets/olap_order_financial_summary.png)

Фінальний аналітичний запит показує по кожній заявці вартість послуг, використаних запчастин, суму оплат і розрахункову загальну вартість.

## Висновок

Підготовлено набір OLAP-запитів для аналізу даних сервісного центру. У запитах використано агрегатні функції, `GROUP BY`, `HAVING`, `JOIN` та підзапити для отримання зведених показників по заявках, платежах, послугах, запчастинах, клієнтах і працівниках. База даних підготовлена для подальшого аналізу структури та нормалізації в лабораторній роботі №5.
