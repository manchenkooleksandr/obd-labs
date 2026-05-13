# Лабораторна робота №2

**Студент:** Манченко Олександр Віталійович  
**Група:** ІО-41  
**Тема:** Перетворення ER-діаграми на схему PostgreSQL

## Предметна область

Система обліку замовлень сервісного центру з ремонту електронної техніки.

## Короткий опис роботи

ER-модель з лабораторної роботи №1 перетворено на реляційну схему PostgreSQL для обліку клієнтів, пристроїв, заявок на ремонт, працівників, ремонтних послуг, запчастин і платежів. Для структури визначено таблиці, ключі, зовнішні ключі, обмеження цілісності та тестовий набір даних.

## Перетворення ER-моделі на реляційну схему

- Кожна сутність ER-моделі стала окремою таблицею.
- Зв’язки `1:N` реалізовано через зовнішні ключі у дочірніх таблицях.
- Зв’язки `M:N` реалізовано через проміжні таблиці `order_services` та `order_parts`.
- Для обов’язкових полів використано `NOT NULL`.
- Для бізнес-правил використано `UNIQUE`, `CHECK` і `DEFAULT`.
- Грошові значення збережено через `NUMERIC(10,2)`.
- Історичні ціни послуг і запчастин у заявці збережено окремо через `actual_price`.

## Таблиці бази даних

### clients

Таблиця зберігає дані про клієнтів сервісного центру. Основні поля: `client_id`, `full_name`, `phone`, `email`, `address`. Primary key: `client_id`. Foreign keys відсутні. Важливі обмеження: `NOT NULL` для всіх основних полів і `UNIQUE` для `email`.

### devices

Таблиця зберігає інформацію про пристрої клієнтів. Основні поля: `device_id`, `client_id`, `device_type`, `brand`, `model`, `serial_number`. Primary key: `device_id`. Foreign key: `client_id` посилається на `clients(client_id)`. Важливі обмеження: `NOT NULL` для основних атрибутів, `UNIQUE` для `serial_number`, `CHECK` для допустимих типів пристроїв.

### employees

Таблиця зберігає дані про працівників сервісного центру. Основні поля: `employee_id`, `full_name`, `position`, `phone`, `email`. Primary key: `employee_id`. Foreign keys відсутні. Важливі обмеження: `NOT NULL` для основних полів і `UNIQUE` для `email`.

### service_categories

Таблиця використовується як довідник категорій ремонтних послуг. Основні поля: `category_id`, `category_name`, `description`. Primary key: `category_id`. Foreign keys відсутні. Важливі обмеження: `NOT NULL` і `UNIQUE` для `category_name`.

### repair_services

Таблиця містить довідник конкретних ремонтних послуг. Основні поля: `service_id`, `category_id`, `service_name`, `base_price`, `description`. Primary key: `service_id`. Foreign key: `category_id` посилається на `service_categories(category_id)`. Важливі обмеження: `NOT NULL` для обов’язкових полів, `UNIQUE` для `service_name`, `CHECK` для невід’ємної базової ціни.

### repair_orders

Таблиця зберігає заявки на ремонт. Основні поля: `order_id`, `client_id`, `device_id`, `employee_id`, `status`, `problem_description`, `created_at`, `completed_at`. Primary key: `order_id`. Foreign keys: `client_id` посилається на `clients(client_id)`, `device_id` на `devices(device_id)`, `employee_id` на `employees(employee_id)`. Важливі обмеження: `NOT NULL` для основних полів, `DEFAULT` для `status` і `created_at`, `CHECK` для допустимих статусів та коректного значення `completed_at`.

### order_services

Таблиця реалізує зв’язок між заявками та послугами. Основні поля: `order_service_id`, `order_id`, `service_id`, `quantity`, `actual_price`. Primary key: `order_service_id`. Foreign keys: `order_id` посилається на `repair_orders(order_id)`, `service_id` на `repair_services(service_id)`. Важливі обмеження: `DEFAULT` для `quantity`, `CHECK` для кількості та фактичної ціни, `UNIQUE(order_id, service_id)` для недопущення дублювання однакової послуги в межах однієї заявки.

### spare_parts

Таблиця зберігає довідник запчастин і складські залишки. Основні поля: `part_id`, `part_name`, `manufacturer`, `unit_price`, `stock_quantity`. Primary key: `part_id`. Foreign keys відсутні. Важливі обмеження: `NOT NULL` для основних полів, `UNIQUE` для `part_name`, `DEFAULT` для `stock_quantity`, `CHECK` для невід’ємної ціни та кількості.

### order_parts

Таблиця реалізує зв’язок між заявками та використаними запчастинами. Основні поля: `order_part_id`, `order_id`, `part_id`, `quantity`, `actual_price`. Primary key: `order_part_id`. Foreign keys: `order_id` посилається на `repair_orders(order_id)`, `part_id` на `spare_parts(part_id)`. Важливі обмеження: `DEFAULT` для `quantity`, `CHECK` для кількості та фактичної ціни, `UNIQUE(order_id, part_id)` для недопущення дублювання однакової запчастини в межах однієї заявки.

### payments

Таблиця зберігає інформацію про платежі за заявками. Основні поля: `payment_id`, `order_id`, `payment_date`, `amount`, `payment_method`, `payment_status`. Primary key: `payment_id`. Foreign key: `order_id` посилається на `repair_orders(order_id)`. Важливі обмеження: `NOT NULL` для основних полів, `DEFAULT` для `payment_status`, `CHECK` для суми, способу оплати та статусу платежу.

## SQL-скрипт створення таблиць

```sql
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_parts CASCADE;
DROP TABLE IF EXISTS order_services CASCADE;
DROP TABLE IF EXISTS repair_orders CASCADE;
DROP TABLE IF EXISTS repair_services CASCADE;
DROP TABLE IF EXISTS spare_parts CASCADE;
DROP TABLE IF EXISTS service_categories CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS devices CASCADE;
DROP TABLE IF EXISTS clients CASCADE;

CREATE TABLE clients (
    client_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    address VARCHAR(255) NOT NULL
);

CREATE TABLE devices (
    device_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id INTEGER NOT NULL,
    device_type VARCHAR(50) NOT NULL,
    brand VARCHAR(80) NOT NULL,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) NOT NULL UNIQUE,
    CONSTRAINT fk_devices_client
        FOREIGN KEY (client_id) REFERENCES clients (client_id),
    CONSTRAINT chk_devices_type
        CHECK (device_type IN ('smartphone', 'laptop', 'tablet', 'headphones', 'monitor'))
);

CREATE TABLE employees (
    employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position VARCHAR(80) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE service_categories (
    category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE repair_services (
    service_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id INTEGER NOT NULL,
    service_name VARCHAR(120) NOT NULL UNIQUE,
    base_price NUMERIC(10, 2) NOT NULL,
    description TEXT,
    CONSTRAINT fk_repair_services_category
        FOREIGN KEY (category_id) REFERENCES service_categories (category_id),
    CONSTRAINT chk_repair_services_base_price
        CHECK (base_price >= 0)
);

CREATE TABLE spare_parts (
    part_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_name VARCHAR(120) NOT NULL UNIQUE,
    manufacturer VARCHAR(120) NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL,
    stock_quantity INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT chk_spare_parts_unit_price
        CHECK (unit_price >= 0),
    CONSTRAINT chk_spare_parts_stock_quantity
        CHECK (stock_quantity >= 0)
);

CREATE TABLE repair_orders (
    order_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id INTEGER NOT NULL,
    device_id INTEGER NOT NULL,
    employee_id INTEGER NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'new',
    problem_description TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    CONSTRAINT fk_repair_orders_client
        FOREIGN KEY (client_id) REFERENCES clients (client_id),
    CONSTRAINT fk_repair_orders_device
        FOREIGN KEY (device_id) REFERENCES devices (device_id),
    CONSTRAINT fk_repair_orders_employee
        FOREIGN KEY (employee_id) REFERENCES employees (employee_id),
    CONSTRAINT chk_repair_orders_status
        CHECK (status IN ('new', 'diagnostics', 'in_progress', 'waiting_parts', 'completed', 'cancelled')),
    CONSTRAINT chk_repair_orders_completed_at
        CHECK (completed_at IS NULL OR completed_at >= created_at)
);

CREATE TABLE order_services (
    order_service_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,
    actual_price NUMERIC(10, 2) NOT NULL,
    CONSTRAINT fk_order_services_order
        FOREIGN KEY (order_id) REFERENCES repair_orders (order_id),
    CONSTRAINT fk_order_services_service
        FOREIGN KEY (service_id) REFERENCES repair_services (service_id),
    CONSTRAINT uq_order_services_order_service
        UNIQUE (order_id, service_id),
    CONSTRAINT chk_order_services_quantity
        CHECK (quantity > 0),
    CONSTRAINT chk_order_services_actual_price
        CHECK (actual_price >= 0)
);

CREATE TABLE order_parts (
    order_part_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL,
    part_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,
    actual_price NUMERIC(10, 2) NOT NULL,
    CONSTRAINT fk_order_parts_order
        FOREIGN KEY (order_id) REFERENCES repair_orders (order_id),
    CONSTRAINT fk_order_parts_part
        FOREIGN KEY (part_id) REFERENCES spare_parts (part_id),
    CONSTRAINT uq_order_parts_order_part
        UNIQUE (order_id, part_id),
    CONSTRAINT chk_order_parts_quantity
        CHECK (quantity > 0),
    CONSTRAINT chk_order_parts_actual_price
        CHECK (actual_price >= 0)
);

CREATE TABLE payments (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL,
    payment_date DATE NOT NULL,
    amount NUMERIC(10, 2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'pending',
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES repair_orders (order_id),
    CONSTRAINT chk_payments_amount
        CHECK (amount > 0),
    CONSTRAINT chk_payments_method
        CHECK (payment_method IN ('cash', 'card', 'bank_transfer')),
    CONSTRAINT chk_payments_status
        CHECK (payment_status IN ('pending', 'paid', 'refunded', 'cancelled'))
);
```

## SQL-скрипт заповнення тестовими даними

```sql
INSERT INTO clients (full_name, phone, email, address) VALUES
    ('Іван Петренко', '+380671112233', 'ivan.petrenko@example.com', 'м. Київ, вул. Січових Стрільців, 12'),
    ('Олена Коваль', '+380931234567', 'olena.koval@example.com', 'м. Львів, вул. Зелена, 45'),
    ('Андрій Мельник', '+380501998877', 'andrii.melnyk@example.com', 'м. Харків, просп. Науки, 18'),
    ('Наталія Шевчук', '+380661234890', 'nataliia.shevchuk@example.com', 'м. Дніпро, вул. Центральна, 7'),
    ('Дмитро Бондар', '+380971110022', 'dmytro.bondar@example.com', 'м. Одеса, вул. Канатна, 31');

INSERT INTO employees (full_name, position, phone, email) VALUES
    ('Сергій Ткаченко', 'адміністратор', '+380671234001', 'serhii.tkachenko@service.local'),
    ('Марина Гнатюк', 'майстер з мобільної техніки', '+380671234002', 'maryna.hnatiuk@service.local'),
    ('Олег Романюк', 'майстер з ноутбуків', '+380671234003', 'oleh.romaniuk@service.local'),
    ('Ірина Савчук', 'майстер з пайки', '+380671234004', 'iryna.savchuk@service.local'),
    ('Вадим Кравець', 'керівник сервісного центру', '+380671234005', 'vadym.kravets@service.local');

INSERT INTO service_categories (category_name, description) VALUES
    ('Діагностика', 'Первинна перевірка та виявлення несправностей пристрою'),
    ('Екран та корпус', 'Роботи із заміни дисплеїв, скла та корпусних елементів'),
    ('Живлення та акумулятор', 'Роботи, пов’язані з акумуляторами та вузлами живлення'),
    ('Охолодження та профілактика', 'Чистка, заміна термоінтерфейсів та профілактичне обслуговування'),
    ('Роз’єми та шлейфи', 'Відновлення та заміна роз’ємів і шлейфів');

INSERT INTO spare_parts (part_name, manufacturer, unit_price, stock_quantity) VALUES
    ('Дисплейний модуль', 'Samsung', 3200.00, 6),
    ('Акумулятор', 'Xiaomi', 1450.00, 10),
    ('Термопаста', 'Arctic', 250.00, 25),
    ('Роз’єм живлення', 'Acer', 380.00, 8),
    ('Шлейф', 'Lenovo', 420.00, 12);

INSERT INTO devices (client_id, device_type, brand, model, serial_number) VALUES
    (1, 'smartphone', 'Samsung', 'Galaxy S21', 'SMG-S21-0001-UA'),
    (2, 'laptop', 'Lenovo', 'IdeaPad 5 15ITL05', 'LNV-IP5-0002-UA'),
    (3, 'tablet', 'Apple', 'iPad Air 4', 'APL-IPAD-0003-UA'),
    (4, 'headphones', 'Sony', 'WH-1000XM4', 'SNY-WH1000XM4-0004'),
    (5, 'monitor', 'Acer', 'Nitro VG240Y', 'ACR-VG240Y-0005-UA');

INSERT INTO repair_services (category_id, service_name, base_price, description) VALUES
    (1, 'Діагностика', 300.00, 'Первинна діагностика пристрою та підтвердження несправності'),
    (2, 'Заміна дисплея', 1800.00, 'Заміна пошкодженого дисплея або дисплейного модуля'),
    (3, 'Заміна акумулятора', 900.00, 'Заміна зношеного або несправного акумулятора'),
    (4, 'Чистка системи охолодження', 850.00, 'Очищення системи охолодження та заміна термопасти'),
    (5, 'Відновлення роз’єму живлення', 1100.00, 'Ремонт або заміна роз’єму живлення');

INSERT INTO repair_orders (client_id, device_id, employee_id, status, problem_description, created_at, completed_at) VALUES
    (1, 1, 2, 'completed', 'Тріщина на екрані після падіння, сенсор працює нестабільно.', '2026-05-01 10:15:00', '2026-05-03 17:20:00'),
    (2, 2, 3, 'in_progress', 'Ноутбук перегрівається та вимикається під навантаженням.', '2026-05-04 09:40:00', NULL),
    (3, 3, 2, 'waiting_parts', 'Планшет швидко розряджається та не тримає заряд.', '2026-05-06 14:10:00', NULL),
    (4, 4, 4, 'diagnostics', 'Навушники не заряджаються через люфт у роз’ємі.', '2026-05-08 11:30:00', NULL),
    (5, 5, 4, 'new', 'Монітор періодично втрачає зображення при підключенні.', '2026-05-10 16:05:00', NULL);

INSERT INTO order_services (order_id, service_id, quantity, actual_price) VALUES
    (1, 1, 1, 300.00),
    (1, 2, 1, 1800.00),
    (2, 1, 1, 300.00),
    (2, 4, 1, 850.00),
    (3, 1, 1, 300.00),
    (3, 3, 1, 950.00),
    (4, 1, 1, 300.00),
    (4, 5, 1, 1150.00),
    (5, 1, 1, 300.00);

INSERT INTO order_parts (order_id, part_id, quantity, actual_price) VALUES
    (1, 1, 1, 3200.00),
    (2, 3, 1, 250.00),
    (3, 2, 1, 1450.00),
    (4, 4, 1, 380.00),
    (5, 5, 1, 420.00);

INSERT INTO payments (order_id, payment_date, amount, payment_method, payment_status) VALUES
    (1, '2026-05-01', 1000.00, 'card', 'paid'),
    (1, '2026-05-03', 4300.00, 'card', 'paid'),
    (2, '2026-05-04', 300.00, 'cash', 'paid'),
    (3, '2026-05-07', 500.00, 'bank_transfer', 'pending'),
    (4, '2026-05-09', 300.00, 'cash', 'cancelled');

SELECT * FROM clients;
SELECT * FROM devices;
SELECT * FROM employees;
SELECT * FROM service_categories;
SELECT * FROM repair_services;
SELECT * FROM repair_orders;
SELECT * FROM order_services;
SELECT * FROM spare_parts;
SELECT * FROM order_parts;
SELECT * FROM payments;

SELECT
    ro.order_id,
    c.full_name AS client_name,
    d.device_type,
    d.brand,
    d.model,
    e.full_name AS employee_name,
    rs.service_name,
    sp.part_name,
    p.amount,
    p.payment_status
FROM repair_orders ro
JOIN clients c ON c.client_id = ro.client_id
JOIN devices d ON d.device_id = ro.device_id
JOIN employees e ON e.employee_id = ro.employee_id
LEFT JOIN order_services os ON os.order_id = ro.order_id
LEFT JOIN repair_services rs ON rs.service_id = os.service_id
LEFT JOIN order_parts op ON op.order_id = ro.order_id
LEFT JOIN spare_parts sp ON sp.part_id = op.part_id
LEFT JOIN payments p ON p.order_id = ro.order_id
ORDER BY ro.order_id, rs.service_name, sp.part_name, p.payment_date;

-- Наступні запити призначені для ручної перевірки обмежень і повинні запускатися окремо.
--
-- INSERT INTO repair_orders (client_id, device_id, employee_id, status, problem_description)
-- VALUES (1, 1, 2, 'unknown_status', 'Некоректний статус для перевірки CHECK.');
--
-- INSERT INTO repair_services (category_id, service_name, base_price, description)
-- VALUES (1, 'Тестова послуга з від’ємною ціною', -50.00, 'Перевірка CHECK для base_price.');
--
-- INSERT INTO spare_parts (part_name, manufacturer, unit_price, stock_quantity)
-- VALUES ('Тестова запчастина', 'TestBrand', 100.00, -3);
--
-- INSERT INTO payments (order_id, payment_date, amount, payment_method, payment_status)
-- VALUES (1, '2026-05-12', -150.00, 'cash', 'paid');
--
-- INSERT INTO devices (client_id, device_type, brand, model, serial_number)
-- VALUES (999, 'smartphone', 'Test', 'Missing FK Device', 'TEST-FK-0001');
```

## Перевірка роботи схеми

- Запуск `schema.sql` створює таблиці, первинні ключі, зовнішні ключі та обмеження.
- Запуск `seed.sql` додає тестові записи до всіх таблиць.
- Запити `SELECT *` показують вміст таблиць після заповнення.
- `JOIN`-запит підтверджує коректність зв’язків між заявками, клієнтами, пристроями, працівниками, послугами, запчастинами та платежами.
- Закоментовані тестові `INSERT`-запити дозволяють вручну перевірити роботу `CHECK`, `UNIQUE` і `FOREIGN KEY`.

## Скріншоти перевірки роботи

![Створення структури бази сервісного центру](assets/service_repair_schema_creation.png)

Після виконання `schema.sql` створюються таблиці бази даних, первинні ключі, зовнішні ключі та обмеження цілісності.

![Завантаження початкового набору даних](assets/initial_service_center_dataset.png)

Після виконання `seed.sql` таблиці заповнюються узгодженими тестовими даними для клієнтів, пристроїв, заявок, послуг, запчастин і платежів.

![Перегляд створених таблиць](assets/table_catalog_overview.png)

Перегляд структури бази підтверджує наявність усіх таблиць, потрібних для моделі сервісного центру.

![Перевірка пов’язаних ремонтних записів](assets/repair_orders_relations_join.png)

JOIN-запит підтверджує, що заявки коректно пов’язані з клієнтами, пристроями, працівниками, послугами, запчастинами та платежами.

![Перевірка обмежень цілісності](assets/integrity_rules_rejection.png)

Ручна перевірка обмежень показує, що база даних відхиляє некоректні статуси, від’ємні значення, дублікати та записи з порушенням зовнішніх ключів.

## Висновок

ER-модель перетворено на PostgreSQL-схему для системи обліку замовлень сервісного центру. Для таблиць визначено первинні та зовнішні ключі, а також обмеження цілісності. Підготовлено тестові дані для перевірки роботи структури. Схема готова для подальших OLTP-запитів у лабораторній роботі №3.
