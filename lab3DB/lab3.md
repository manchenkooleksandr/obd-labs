# Лабораторна робота №3

**Студент:** Манченко Олександр Віталійович  
**Група:** ІО-41  
**Тема:** Маніпулювання даними SQL. OLTP-запити

## Предметна область

Система обліку замовлень сервісного центру з ремонту електронної техніки.

## Короткий опис роботи

Для PostgreSQL-схеми з лабораторної роботи №2 підготовлено набір OLTP-запитів для вибірки, додавання, оновлення та видалення даних. Запити орієнтовані на типові операції сервісного центру: перегляд клієнтів і заявок, створення нового звернення, зміна стану ремонту та безпечне видалення тестових записів.

## Підготовка бази даних до виконання запитів

Перед виконанням лабораторної роботи потрібно послідовно запустити:

1. `schema.sql` з лабораторної роботи №2.
2. `seed.sql` з лабораторної роботи №2.
3. `oltp_queries.sql` з лабораторної роботи №3.

`schema.sql` створює структуру таблиць і всі обмеження цілісності. `seed.sql` додає початкові тестові дані для сервісного центру. `oltp_queries.sql` демонструє DML-операції `SELECT`, `INSERT`, `UPDATE` та `DELETE` над уже створеною і заповненою базою даних.

## SELECT-запити

Запити `SELECT` у файлі `oltp_queries.sql` використовуються для перевірки поточного стану даних перед змінами та для отримання потрібної інформації з таблиць.

- Запит вибору контактних даних клієнтів використовує таблицю `clients` і повертає `client_id`, ім’я, телефон та email усіх клієнтів.
- Запит вибору заявок за статусом використовує таблицю `repair_orders` і повертає лише завершені заявки зі статусом `completed`.
- Запит вибору пристроїв конкретного клієнта використовує таблиці `devices` і `clients`, фільтрує записи за email клієнта та повертає його пристрої.
- Запит вибору платежів по конкретній заявці використовує таблицю `payments` і показує всі платежі для заявки з певним `order_id`.
- Запит вибору послуг дорожчих за задану суму використовує таблицю `repair_services` і повертає послуги, для яких `base_price` перевищує встановлене значення.
- `JOIN`-запит по заявках використовує таблиці `repair_orders`, `clients`, `devices` та `employees` і показує заявку разом із клієнтом, пристроєм, відповідальним працівником і статусом.
- Додатковий `JOIN`-запит по послугах і запчастинах використовує `repair_orders`, `order_services`, `repair_services`, `order_parts`, `spare_parts` і показує склад робіт та використаних запчастин у межах заявок.

## INSERT-запити

Запити `INSERT` додають новий тестовий сценарій обслуговування до вже наявної бази.

- До таблиці `clients` додається новий клієнт Юрій Литвиненко з реалістичними контактними даними.
- До таблиці `devices` додається новий ноутбук `Asus VivoBook 15`, який зв’язується з клієнтом через підзапит по унікальному `email`.
- До таблиці `repair_orders` додається нова заявка на ремонт із проблемою клавіатури. Зв’язок із клієнтом, пристроєм і працівником визначається через підзапити по `email` та `serial_number`.
- До таблиці `order_services` додається послуга `Діагностика` для нової заявки.
- До таблиці `payments` додається тестовий платіж-передоплата для нової заявки.

## UPDATE-запити

Запити `UPDATE` змінюють лише окремі записи, тому в кожному випадку використовується `WHERE`.

- Оновлення статусу заявки змінює запис нової заявки з `new` на `in_progress`.
- Оновлення `completed_at` встановлює дату завершення після переведення заявки у статус `completed`.
- Оновлення залишку запчастини зменшує `stock_quantity` для запчастини `Шлейф` після моделювання використання.
- Додатково оновлюється контактний телефон нового клієнта.

Результат кожного оновлення перевіряється окремими `SELECT`-запитами до і після зміни, щоб було видно, які саме рядки змінюються.

## DELETE-запити

Запити `DELETE` виконуються тільки для тестових записів, створених у межах цієї лабораторної роботи, і тільки з використанням `WHERE`.

- Перший `DELETE` видаляє тестовий платіж-передоплату для нової заявки.
- Другий `DELETE` видаляє тестовий запис про послугу `Діагностика`, додану до нової заявки.

Таке видалення є безпечним, оскільки не зачіпає вихідні записи з `seed.sql`. Перед кожним видаленням виконується `SELECT` з тим самим фільтром, щоб перевірити, які саме записи будуть видалені.

## SQL-скрипт OLTP-запитів

```sql
-- SELECT-запити

-- Вибір контактних даних клієнтів.
SELECT client_id, full_name, phone, email
FROM clients
ORDER BY full_name;

-- Вибір заявок зі статусом виконання.
SELECT order_id, client_id, device_id, employee_id, status, created_at, completed_at
FROM repair_orders
WHERE status = 'completed'
ORDER BY completed_at;

-- Вибір пристроїв конкретного клієнта.
SELECT d.device_id, d.device_type, d.brand, d.model, d.serial_number
FROM devices d
JOIN clients c ON c.client_id = d.client_id
WHERE c.email = 'olena.koval@example.com';

-- Вибір платежів по конкретній заявці.
SELECT payment_id, order_id, payment_date, amount, payment_method, payment_status
FROM payments
WHERE order_id = 1
ORDER BY payment_date;

-- Вибір послуг дорожчих за задану суму.
SELECT service_id, service_name, base_price
FROM repair_services
WHERE base_price > 800.00
ORDER BY base_price DESC;

-- Вибір заявок з даними про клієнта, пристрій і працівника.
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

-- Вибір послуг і запчастин у межах заявок.
SELECT
    ro.order_id,
    rs.service_name,
    os.quantity AS service_quantity,
    os.actual_price AS service_price,
    sp.part_name,
    op.quantity AS part_quantity,
    op.actual_price AS part_price
FROM repair_orders ro
LEFT JOIN order_services os ON os.order_id = ro.order_id
LEFT JOIN repair_services rs ON rs.service_id = os.service_id
LEFT JOIN order_parts op ON op.order_id = ro.order_id
LEFT JOIN spare_parts sp ON sp.part_id = op.part_id
ORDER BY ro.order_id, rs.service_name, sp.part_name;

-- INSERT-запити

-- Додавання нового клієнта.
INSERT INTO clients (full_name, phone, email, address)
VALUES ('Юрій Литвиненко', '+380681234321', 'yurii.lytvynenko@example.com', 'м. Вінниця, вул. Соборна, 24');

-- Перевірка нового клієнта.
SELECT client_id, full_name, phone, email, address
FROM clients
WHERE email = 'yurii.lytvynenko@example.com';

-- Додавання нового пристрою для клієнта.
INSERT INTO devices (client_id, device_type, brand, model, serial_number)
VALUES (
    (SELECT client_id FROM clients WHERE email = 'yurii.lytvynenko@example.com'),
    'laptop',
    'Asus',
    'VivoBook 15',
    'ASUS-VB15-YL-2026'
);

-- Перевірка нового пристрою.
SELECT device_id, client_id, device_type, brand, model, serial_number
FROM devices
WHERE serial_number = 'ASUS-VB15-YL-2026';

-- Додавання нової заявки на ремонт.
INSERT INTO repair_orders (client_id, device_id, employee_id, status, problem_description)
VALUES (
    (SELECT client_id FROM clients WHERE email = 'yurii.lytvynenko@example.com'),
    (SELECT device_id FROM devices WHERE serial_number = 'ASUS-VB15-YL-2026'),
    (SELECT employee_id FROM employees WHERE email = 'oleh.romaniuk@service.local'),
    'new',
    'Проблема з клавіатурою: частина клавіш не спрацьовує після залиття.'
);

-- Перевірка нової заявки.
SELECT order_id, client_id, device_id, employee_id, status, problem_description
FROM repair_orders
WHERE device_id = (SELECT device_id FROM devices WHERE serial_number = 'ASUS-VB15-YL-2026');

-- Додавання послуги до нової заявки.
INSERT INTO order_services (order_id, service_id, quantity, actual_price)
VALUES (
    (SELECT ro.order_id
     FROM repair_orders ro
     JOIN devices d ON d.device_id = ro.device_id
     WHERE d.serial_number = 'ASUS-VB15-YL-2026'),
    (SELECT service_id FROM repair_services WHERE service_name = 'Діагностика'),
    1,
    300.00
);

-- Додавання тестового платежу для нової заявки.
INSERT INTO payments (order_id, payment_date, amount, payment_method, payment_status)
VALUES (
    (SELECT ro.order_id
     FROM repair_orders ro
     JOIN devices d ON d.device_id = ro.device_id
     WHERE d.serial_number = 'ASUS-VB15-YL-2026'),
    DATE '2026-05-20',
    400.00,
    'card',
    'pending'
);

-- Перевірка пов’язаних нових записів.
SELECT
    ro.order_id,
    c.full_name AS client_name,
    d.brand,
    d.model,
    rs.service_name,
    p.amount,
    p.payment_status
FROM repair_orders ro
JOIN clients c ON c.client_id = ro.client_id
JOIN devices d ON d.device_id = ro.device_id
LEFT JOIN order_services os ON os.order_id = ro.order_id
LEFT JOIN repair_services rs ON rs.service_id = os.service_id
LEFT JOIN payments p ON p.order_id = ro.order_id
WHERE c.email = 'yurii.lytvynenko@example.com'
ORDER BY ro.order_id, p.payment_date;

-- UPDATE-запити

-- Перевірка заявки перед зміною статусу.
SELECT order_id, status, completed_at
FROM repair_orders
WHERE device_id = (SELECT device_id FROM devices WHERE serial_number = 'ASUS-VB15-YL-2026');

-- Оновлення статусу конкретної заявки.
UPDATE repair_orders
SET status = 'in_progress'
WHERE device_id = (SELECT device_id FROM devices WHERE serial_number = 'ASUS-VB15-YL-2026');

-- Перевірка заявки перед встановленням дати завершення.
SELECT order_id, status, completed_at
FROM repair_orders
WHERE device_id = (SELECT device_id FROM devices WHERE serial_number = 'ASUS-VB15-YL-2026');

-- Оновлення completed_at для завершеної заявки.
UPDATE repair_orders
SET status = 'completed',
    completed_at = TIMESTAMP '2026-05-21 18:30:00'
WHERE device_id = (SELECT device_id FROM devices WHERE serial_number = 'ASUS-VB15-YL-2026');

-- Перевірка запчастини перед зміною залишку.
SELECT part_id, part_name, stock_quantity
FROM spare_parts
WHERE part_name = 'Шлейф';

-- Оновлення залишку запчастини після використання.
UPDATE spare_parts
SET stock_quantity = stock_quantity - 1
WHERE part_name = 'Шлейф';

-- Перевірка клієнта перед зміною телефону.
SELECT client_id, full_name, phone
FROM clients
WHERE email = 'yurii.lytvynenko@example.com';

-- Оновлення контактного телефону клієнта.
UPDATE clients
SET phone = '+380681234999'
WHERE email = 'yurii.lytvynenko@example.com';

-- Перевірка результатів оновлення.
SELECT
    c.full_name,
    c.phone,
    ro.status,
    ro.completed_at,
    sp.part_name,
    sp.stock_quantity
FROM clients c
JOIN repair_orders ro ON ro.client_id = c.client_id
JOIN devices d ON d.device_id = ro.device_id
JOIN spare_parts sp ON sp.part_name = 'Шлейф'
WHERE c.email = 'yurii.lytvynenko@example.com'
  AND d.serial_number = 'ASUS-VB15-YL-2026';

-- DELETE-запити

-- Перевірка тестового платежу перед видаленням.
SELECT payment_id, order_id, amount, payment_status
FROM payments
WHERE order_id = (
    SELECT ro.order_id
    FROM repair_orders ro
    JOIN devices d ON d.device_id = ro.device_id
    WHERE d.serial_number = 'ASUS-VB15-YL-2026'
)
  AND amount = 400.00
  AND payment_date = DATE '2026-05-20';

-- Видалення тестового платежу.
DELETE FROM payments
WHERE order_id = (
    SELECT ro.order_id
    FROM repair_orders ro
    JOIN devices d ON d.device_id = ro.device_id
    WHERE d.serial_number = 'ASUS-VB15-YL-2026'
)
  AND amount = 400.00
  AND payment_date = DATE '2026-05-20';

-- Перевірка тестової послуги в заявці перед видаленням.
SELECT os.order_service_id, os.order_id, rs.service_name, os.actual_price
FROM order_services os
JOIN repair_services rs ON rs.service_id = os.service_id
WHERE os.order_id = (
    SELECT ro.order_id
    FROM repair_orders ro
    JOIN devices d ON d.device_id = ro.device_id
    WHERE d.serial_number = 'ASUS-VB15-YL-2026'
)
  AND rs.service_name = 'Діагностика';

-- Видалення тестової послуги із заявки.
DELETE FROM order_services
WHERE order_id = (
    SELECT ro.order_id
    FROM repair_orders ro
    JOIN devices d ON d.device_id = ro.device_id
    WHERE d.serial_number = 'ASUS-VB15-YL-2026'
)
  AND service_id = (
    SELECT service_id
    FROM repair_services
    WHERE service_name = 'Діагностика'
);

-- Перевірка результатів після змін

-- Перевірка нового клієнта після всіх операцій.
SELECT client_id, full_name, phone, email
FROM clients
WHERE email = 'yurii.lytvynenko@example.com';

-- Перевірка нової заявки після оновлення і видалення залежних записів.
SELECT
    ro.order_id,
    ro.status,
    ro.completed_at,
    d.serial_number,
    c.full_name AS client_name
FROM repair_orders ro
JOIN devices d ON d.device_id = ro.device_id
JOIN clients c ON c.client_id = ro.client_id
WHERE d.serial_number = 'ASUS-VB15-YL-2026';

-- Перевірка відсутності тестового платежу.
SELECT payment_id, order_id, amount
FROM payments
WHERE order_id = (
    SELECT ro.order_id
    FROM repair_orders ro
    JOIN devices d ON d.device_id = ro.device_id
    WHERE d.serial_number = 'ASUS-VB15-YL-2026'
);

-- Перевірка відсутності тестової послуги в новій заявці.
SELECT os.order_service_id, os.order_id, rs.service_name
FROM order_services os
JOIN repair_services rs ON rs.service_id = os.service_id
WHERE os.order_id = (
    SELECT ro.order_id
    FROM repair_orders ro
    JOIN devices d ON d.device_id = ro.device_id
    WHERE d.serial_number = 'ASUS-VB15-YL-2026'
);

-- Підсумковий перегляд актуального стану заявки.
SELECT
    ro.order_id,
    c.full_name AS client_name,
    d.brand,
    d.model,
    ro.status,
    ro.completed_at
FROM repair_orders ro
JOIN clients c ON c.client_id = ro.client_id
JOIN devices d ON d.device_id = ro.device_id
WHERE c.email = 'yurii.lytvynenko@example.com';
```

## Перевірка виконання запитів

- `SELECT`-запити повертають дані з таблиць клієнтів, пристроїв, заявок, послуг і платежів.
- `INSERT`-запити додають нового клієнта, його пристрій, заявку та пов’язані записи.
- `UPDATE`-запити змінюють тільки ті записи, які були відібрані через `WHERE`.
- `DELETE`-запити видаляють тільки тестові записи, створені під час виконання лабораторної роботи.
- Фінальні `SELECT`-запити показують актуальний стан даних після всіх змін.

## Скріншоти перевірки роботи

![Виконання SELECT-запитів для сервісного центру](assets/oltp_select_service_requests.png)

SELECT-запити повертають записи з таблиць клієнтів, пристроїв, заявок, послуг і платежів з використанням фільтрації та вибору потрібних полів.

![Додавання нового клієнта та заявки](assets/oltp_insert_new_repair_case.png)

INSERT-запити додають нового клієнта, його пристрій, ремонтну заявку та пов’язані записи в таблиці бази даних.

![Оновлення статусу ремонтної заявки](assets/oltp_update_order_progress.png)

UPDATE-запити змінюють статус заявки, дату завершення або інші дані тільки для записів, відібраних через WHERE.

![Безпечне видалення тестових записів](assets/oltp_delete_test_records.png)

DELETE-запити видаляють лише тестові записи, створені під час виконання лабораторної роботи, без пошкодження початкових даних.

![Підсумкова перевірка стану бази](assets/oltp_final_database_state.png)

Фінальні SELECT-запити підтверджують, що додавання, оновлення та видалення даних виконані коректно.

## Висновок

Підготовлено набір OLTP-запитів для роботи з базою даних сервісного центру. Виконано вибірку, додавання, оновлення та видалення даних з обов’язковим використанням `WHERE` для `UPDATE` і `DELETE`. Результати кожної зміни перевіряються через `SELECT`-запити. База даних готова для подальших аналітичних OLAP-запитів у лабораторній роботі №4.
