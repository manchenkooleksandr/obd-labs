# Лабораторна робота №5

**Студент:** Манченко Олександр Віталійович  
**Група:** ІО-41  
**Тема:** Нормалізація бази даних

## Предметна область

Система обліку замовлень сервісного центру з ремонту електронної техніки.

## Короткий опис роботи

Схема бази даних із лабораторної роботи №2 проаналізована з погляду функціональних залежностей, нормальних форм і можливих аномалій. На основі цього аналізу підготовлено оновлену структуру таблиць у 3НФ із довідниками для повторюваних значень і більш атомарним поданням адреси клієнта.

## Аналіз початкової схеми

Початкова схема з лабораторної роботи №2 містить таблиці `clients`, `devices`, `employees`, `service_categories`, `repair_services`, `spare_parts`, `repair_orders`, `order_services`, `order_parts`, `payments`. Вона вже має окремі таблиці для основних сутностей, первинні ключі, зовнішні ключі та зв’язувальні таблиці для зв’язків багато-до-багатьох.

Основна структура цієї моделі вже близька до 3НФ, тому нормалізація не потребує повного перепроєктування всієї бази. Проблемними місцями є не логіка предметної області, а повторювані довідникові текстові значення та недостатня атомарність окремих атрибутів, насамперед адреси клієнта.

## Виявлені проблеми та можливі аномалії

1. Поле `clients.address` зберігає місто, вулицю та будинок одним рядком. Це ускладнює фільтрацію клієнтів за містом або вулицею.
2. Поле `devices.device_type` повторює однакові текстові значення для різних пристроїв. Через це можлива помилка введення, наприклад `laptop` і `notebook` для одного типу пристрою.
3. Поле `employees.position` повторює назви посад. Якщо назва посади змінюється, її потрібно оновлювати в багатьох рядках.
4. Поле `repair_orders.status` повторює статуси заявок. Це створює ризик появи різних варіантів одного статусу.
5. Поля `payments.payment_method` і `payments.payment_status` повторюють текстові значення способів оплати та статусів платежів.
6. У таблицях `order_services` та `order_parts` фактичні ціни `actual_price` зберігаються правильно, бо вони фіксують історичну ціну в момент виконання заявки і не повинні автоматично змінюватися після зміни базової ціни.

## Функціональні залежності

### Початкова схема

`clients`  
`client_id -> full_name, phone, email, address`  
`email -> client_id, full_name, phone, address`

`devices`  
`device_id -> client_id, device_type, brand, model, serial_number`  
`serial_number -> device_id, client_id, device_type, brand, model`

`employees`  
`employee_id -> full_name, position, phone, email`  
`email -> employee_id, full_name, position, phone`

`service_categories`  
`category_id -> category_name, description`  
`category_name -> category_id, description`

`repair_services`  
`service_id -> category_id, service_name, base_price, description`  
`service_name -> service_id, category_id, base_price, description`

`spare_parts`  
`part_id -> part_name, manufacturer, unit_price, stock_quantity`  
`part_name -> part_id, manufacturer, unit_price, stock_quantity`

`repair_orders`  
`order_id -> client_id, device_id, employee_id, status, problem_description, created_at, completed_at`

`order_services`  
`order_service_id -> order_id, service_id, quantity, actual_price`  
`order_id, service_id -> quantity, actual_price`

`order_parts`  
`order_part_id -> order_id, part_id, quantity, actual_price`  
`order_id, part_id -> quantity, actual_price`

`payments`  
`payment_id -> order_id, payment_date, amount, payment_method, payment_status`

### Нормалізована схема

`device_types`  
`device_type_id -> type_name`  
`type_name -> device_type_id`

`employee_positions`  
`position_id -> position_name`  
`position_name -> position_id`

`order_statuses`  
`status_id -> status_name`  
`status_name -> status_id`

`payment_methods`  
`payment_method_id -> method_name`  
`method_name -> payment_method_id`

`payment_statuses`  
`payment_status_id -> status_name`  
`status_name -> payment_status_id`

## Перевірка нормальних форм

### 1НФ

- Більшість таблиць початкової схеми вже має атомарні поля.
- Поле `clients.address` є слабким місцем, бо адреса збережена одним текстовим рядком.
- У нормалізованій схемі адресу розділено на `city`, `street`, `building`.

### 2НФ

- Більшість таблиць має простий surrogate primary key, тому часткових залежностей від складеного ключа немає.
- У зв’язувальних таблицях `order_services` і `order_parts` додатково існує унікальна пара `order_id + service_id` або `order_id + part_id`.
- `quantity` і `actual_price` залежать від усієї пари, а не від окремої її частини.

### 3НФ

- Повторювані довідникові значення винесено в окремі таблиці.
- `devices.device_type` замінено на `device_type_id`.
- `employees.position` замінено на `position_id`.
- `repair_orders.status` замінено на `status_id`.
- `payments.payment_method` замінено на `payment_method_id`.
- `payments.payment_status` замінено на `payment_status_id`.
- Неключові атрибути залежать від ключів своїх таблиць, а не від інших неключових полів.

## Перехід до 1НФ

Початково:  
`clients(client_id, full_name, phone, email, address)`

Після уточнення атомарності:  
`clients(client_id, full_name, phone, email, city, street, building)`

Адреса стала зручнішою для пошуку, фільтрації та оновлення. Наприклад, можна окремо вибирати клієнтів із певного міста або аналізувати розподіл клієнтів за вулицями без додаткового розбору текстового рядка.

## Перехід до 2НФ

Часткові залежності для основних таблиць не виникають через використання простих первинних ключів. Для зв’язувальних таблиць порядок залежностей такий:

`order_services`  
`order_id, service_id -> quantity, actual_price`

`order_parts`  
`order_id, part_id -> quantity, actual_price`

Ці атрибути залежать від повного змісту зв’язку заявки з послугою або заявки із запчастиною, а не від окремого `order_id` чи окремого `service_id` / `part_id`.

## Перехід до 3НФ

Повторювані довідникові значення винесено в нові таблиці:

- `device_types(device_type_id, type_name)`
- `employee_positions(position_id, position_name)`
- `order_statuses(status_id, status_name)`
- `payment_methods(payment_method_id, method_name)`
- `payment_statuses(payment_status_id, status_name)`

Після цього:

- `devices` зберігає `device_type_id` замість текстового `device_type`;
- `employees` зберігає `position_id` замість текстового `position`;
- `repair_orders` зберігає `status_id` замість текстового `status`;
- `payments` зберігає `payment_method_id` і `payment_status_id` замість текстових значень.

## Порівняння початкової та нормалізованої структури

| Початкова таблиця | Проблема | Нормалізоване рішення | Результат |
|---|---|---|---|
| clients | `address` збережено одним рядком | `city`, `street`, `building` | атомарніша структура адреси |
| devices | повторюваний `device_type` | `device_types` + `device_type_id` | контрольований довідник типів |
| employees | повторюваний `position` | `employee_positions` + `position_id` | однакові назви посад |
| repair_orders | повторюваний `status` | `order_statuses` + `status_id` | контроль статусів заявок |
| payments | повторювані `payment_method` і `payment_status` | `payment_methods`, `payment_statuses` | контроль платіжних значень |

## Нормалізована ER-діаграма

![Нормалізована ER-діаграма](assets/normalization_er_diagram.png)

## SQL-скрипт нормалізованої схеми

```sql
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_parts CASCADE;
DROP TABLE IF EXISTS order_services CASCADE;
DROP TABLE IF EXISTS repair_orders CASCADE;
DROP TABLE IF EXISTS repair_services CASCADE;
DROP TABLE IF EXISTS spare_parts CASCADE;
DROP TABLE IF EXISTS service_categories CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS employee_positions CASCADE;
DROP TABLE IF EXISTS devices CASCADE;
DROP TABLE IF EXISTS device_types CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS payment_methods CASCADE;
DROP TABLE IF EXISTS payment_statuses CASCADE;
DROP TABLE IF EXISTS order_statuses CASCADE;

CREATE TABLE device_types (
    device_type_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE employee_positions (
    position_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    position_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE order_statuses (
    status_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    status_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE payment_methods (
    payment_method_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    method_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE payment_statuses (
    payment_status_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    status_name VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE clients (
    client_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    city VARCHAR(100) NOT NULL,
    street VARCHAR(120) NOT NULL,
    building VARCHAR(20) NOT NULL
);

CREATE TABLE devices (
    device_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id INTEGER NOT NULL,
    device_type_id INTEGER NOT NULL,
    brand VARCHAR(80) NOT NULL,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) NOT NULL UNIQUE,
    CONSTRAINT fk_devices_client
        FOREIGN KEY (client_id) REFERENCES clients (client_id),
    CONSTRAINT fk_devices_device_type
        FOREIGN KEY (device_type_id) REFERENCES device_types (device_type_id)
);

CREATE TABLE employees (
    employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position_id INTEGER NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    CONSTRAINT fk_employees_position
        FOREIGN KEY (position_id) REFERENCES employee_positions (position_id)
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
    status_id INTEGER NOT NULL,
    problem_description TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    CONSTRAINT fk_repair_orders_client
        FOREIGN KEY (client_id) REFERENCES clients (client_id),
    CONSTRAINT fk_repair_orders_device
        FOREIGN KEY (device_id) REFERENCES devices (device_id),
    CONSTRAINT fk_repair_orders_employee
        FOREIGN KEY (employee_id) REFERENCES employees (employee_id),
    CONSTRAINT fk_repair_orders_status
        FOREIGN KEY (status_id) REFERENCES order_statuses (status_id),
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
    payment_method_id INTEGER NOT NULL,
    payment_status_id INTEGER NOT NULL,
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES repair_orders (order_id),
    CONSTRAINT fk_payments_method
        FOREIGN KEY (payment_method_id) REFERENCES payment_methods (payment_method_id),
    CONSTRAINT fk_payments_status
        FOREIGN KEY (payment_status_id) REFERENCES payment_statuses (payment_status_id),
    CONSTRAINT chk_payments_amount
        CHECK (amount > 0)
);

INSERT INTO device_types (type_name) VALUES
    ('smartphone'),
    ('laptop'),
    ('tablet'),
    ('headphones'),
    ('monitor');

INSERT INTO employee_positions (position_name) VALUES
    ('адміністратор'),
    ('майстер з мобільної техніки'),
    ('майстер з ноутбуків'),
    ('майстер з пайки'),
    ('керівник сервісного центру');

INSERT INTO order_statuses (status_name) VALUES
    ('new'),
    ('diagnostics'),
    ('in_progress'),
    ('waiting_parts'),
    ('completed'),
    ('cancelled');

INSERT INTO payment_methods (method_name) VALUES
    ('cash'),
    ('card'),
    ('bank_transfer');

INSERT INTO payment_statuses (status_name) VALUES
    ('pending'),
    ('paid'),
    ('refunded'),
    ('cancelled');

INSERT INTO clients (full_name, phone, email, city, street, building) VALUES
    ('Іван Петренко', '+380671112233', 'ivan.petrenko@example.com', 'Київ', 'Січових Стрільців', '12'),
    ('Олена Коваль', '+380931234567', 'olena.koval@example.com', 'Львів', 'Зелена', '45'),
    ('Андрій Мельник', '+380501998877', 'andrii.melnyk@example.com', 'Харків', 'Науки', '18'),
    ('Наталія Шевчук', '+380661234890', 'nataliia.shevchuk@example.com', 'Дніпро', 'Центральна', '7'),
    ('Дмитро Бондар', '+380971110022', 'dmytro.bondar@example.com', 'Одеса', 'Канатна', '31');

INSERT INTO employees (full_name, position_id, phone, email) VALUES
    ('Сергій Ткаченко', (SELECT position_id FROM employee_positions WHERE position_name = 'адміністратор'), '+380671234001', 'serhii.tkachenko@service.local'),
    ('Марина Гнатюк', (SELECT position_id FROM employee_positions WHERE position_name = 'майстер з мобільної техніки'), '+380671234002', 'maryna.hnatiuk@service.local'),
    ('Олег Романюк', (SELECT position_id FROM employee_positions WHERE position_name = 'майстер з ноутбуків'), '+380671234003', 'oleh.romaniuk@service.local'),
    ('Ірина Савчук', (SELECT position_id FROM employee_positions WHERE position_name = 'майстер з пайки'), '+380671234004', 'iryna.savchuk@service.local'),
    ('Вадим Кравець', (SELECT position_id FROM employee_positions WHERE position_name = 'керівник сервісного центру'), '+380671234005', 'vadym.kravets@service.local');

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

INSERT INTO devices (client_id, device_type_id, brand, model, serial_number) VALUES
    ((SELECT client_id FROM clients WHERE email = 'ivan.petrenko@example.com'), (SELECT device_type_id FROM device_types WHERE type_name = 'smartphone'), 'Samsung', 'Galaxy S21', 'SMG-S21-0001-UA'),
    ((SELECT client_id FROM clients WHERE email = 'olena.koval@example.com'), (SELECT device_type_id FROM device_types WHERE type_name = 'laptop'), 'Lenovo', 'IdeaPad 5 15ITL05', 'LNV-IP5-0002-UA'),
    ((SELECT client_id FROM clients WHERE email = 'andrii.melnyk@example.com'), (SELECT device_type_id FROM device_types WHERE type_name = 'tablet'), 'Apple', 'iPad Air 4', 'APL-IPAD-0003-UA'),
    ((SELECT client_id FROM clients WHERE email = 'nataliia.shevchuk@example.com'), (SELECT device_type_id FROM device_types WHERE type_name = 'headphones'), 'Sony', 'WH-1000XM4', 'SNY-WH1000XM4-0004'),
    ((SELECT client_id FROM clients WHERE email = 'dmytro.bondar@example.com'), (SELECT device_type_id FROM device_types WHERE type_name = 'monitor'), 'Acer', 'Nitro VG240Y', 'ACR-VG240Y-0005-UA');

INSERT INTO repair_services (category_id, service_name, base_price, description) VALUES
    ((SELECT category_id FROM service_categories WHERE category_name = 'Діагностика'), 'Діагностика', 300.00, 'Первинна діагностика пристрою та підтвердження несправності'),
    ((SELECT category_id FROM service_categories WHERE category_name = 'Екран та корпус'), 'Заміна дисплея', 1800.00, 'Заміна пошкодженого дисплея або дисплейного модуля'),
    ((SELECT category_id FROM service_categories WHERE category_name = 'Живлення та акумулятор'), 'Заміна акумулятора', 900.00, 'Заміна зношеного або несправного акумулятора'),
    ((SELECT category_id FROM service_categories WHERE category_name = 'Охолодження та профілактика'), 'Чистка системи охолодження', 850.00, 'Очищення системи охолодження та заміна термопасти'),
    ((SELECT category_id FROM service_categories WHERE category_name = 'Роз’єми та шлейфи'), 'Відновлення роз’єму живлення', 1100.00, 'Ремонт або заміна роз’єму живлення');

INSERT INTO repair_orders (client_id, device_id, employee_id, status_id, problem_description, created_at, completed_at) VALUES
    ((SELECT client_id FROM clients WHERE email = 'ivan.petrenko@example.com'), (SELECT device_id FROM devices WHERE serial_number = 'SMG-S21-0001-UA'), (SELECT employee_id FROM employees WHERE email = 'maryna.hnatiuk@service.local'), (SELECT status_id FROM order_statuses WHERE status_name = 'completed'), 'Тріщина на екрані після падіння, сенсор працює нестабільно.', '2026-05-01 10:15:00', '2026-05-03 17:20:00'),
    ((SELECT client_id FROM clients WHERE email = 'olena.koval@example.com'), (SELECT device_id FROM devices WHERE serial_number = 'LNV-IP5-0002-UA'), (SELECT employee_id FROM employees WHERE email = 'oleh.romaniuk@service.local'), (SELECT status_id FROM order_statuses WHERE status_name = 'in_progress'), 'Ноутбук перегрівається та вимикається під навантаженням.', '2026-05-04 09:40:00', NULL),
    ((SELECT client_id FROM clients WHERE email = 'andrii.melnyk@example.com'), (SELECT device_id FROM devices WHERE serial_number = 'APL-IPAD-0003-UA'), (SELECT employee_id FROM employees WHERE email = 'maryna.hnatiuk@service.local'), (SELECT status_id FROM order_statuses WHERE status_name = 'waiting_parts'), 'Планшет швидко розряджається та не тримає заряд.', '2026-05-06 14:10:00', NULL),
    ((SELECT client_id FROM clients WHERE email = 'nataliia.shevchuk@example.com'), (SELECT device_id FROM devices WHERE serial_number = 'SNY-WH1000XM4-0004'), (SELECT employee_id FROM employees WHERE email = 'iryna.savchuk@service.local'), (SELECT status_id FROM order_statuses WHERE status_name = 'diagnostics'), 'Навушники не заряджаються через люфт у роз’ємі.', '2026-05-08 11:30:00', NULL),
    ((SELECT client_id FROM clients WHERE email = 'dmytro.bondar@example.com'), (SELECT device_id FROM devices WHERE serial_number = 'ACR-VG240Y-0005-UA'), (SELECT employee_id FROM employees WHERE email = 'iryna.savchuk@service.local'), (SELECT status_id FROM order_statuses WHERE status_name = 'new'), 'Монітор періодично втрачає зображення при підключенні.', '2026-05-10 16:05:00', NULL);

INSERT INTO order_services (order_id, service_id, quantity, actual_price) VALUES
    (1, (SELECT service_id FROM repair_services WHERE service_name = 'Діагностика'), 1, 300.00),
    (1, (SELECT service_id FROM repair_services WHERE service_name = 'Заміна дисплея'), 1, 1800.00),
    (2, (SELECT service_id FROM repair_services WHERE service_name = 'Діагностика'), 1, 300.00),
    (2, (SELECT service_id FROM repair_services WHERE service_name = 'Чистка системи охолодження'), 1, 850.00),
    (3, (SELECT service_id FROM repair_services WHERE service_name = 'Діагностика'), 1, 300.00),
    (3, (SELECT service_id FROM repair_services WHERE service_name = 'Заміна акумулятора'), 1, 950.00),
    (4, (SELECT service_id FROM repair_services WHERE service_name = 'Діагностика'), 1, 300.00),
    (4, (SELECT service_id FROM repair_services WHERE service_name = 'Відновлення роз’єму живлення'), 1, 1150.00),
    (5, (SELECT service_id FROM repair_services WHERE service_name = 'Діагностика'), 1, 300.00);

INSERT INTO order_parts (order_id, part_id, quantity, actual_price) VALUES
    (1, (SELECT part_id FROM spare_parts WHERE part_name = 'Дисплейний модуль'), 1, 3200.00),
    (2, (SELECT part_id FROM spare_parts WHERE part_name = 'Термопаста'), 1, 250.00),
    (3, (SELECT part_id FROM spare_parts WHERE part_name = 'Акумулятор'), 1, 1450.00),
    (4, (SELECT part_id FROM spare_parts WHERE part_name = 'Роз’єм живлення'), 1, 380.00),
    (5, (SELECT part_id FROM spare_parts WHERE part_name = 'Шлейф'), 1, 420.00);

INSERT INTO payments (order_id, payment_date, amount, payment_method_id, payment_status_id) VALUES
    (1, '2026-05-01', 1000.00, (SELECT payment_method_id FROM payment_methods WHERE method_name = 'card'), (SELECT payment_status_id FROM payment_statuses WHERE status_name = 'paid')),
    (1, '2026-05-03', 4300.00, (SELECT payment_method_id FROM payment_methods WHERE method_name = 'card'), (SELECT payment_status_id FROM payment_statuses WHERE status_name = 'paid')),
    (2, '2026-05-04', 300.00, (SELECT payment_method_id FROM payment_methods WHERE method_name = 'cash'), (SELECT payment_status_id FROM payment_statuses WHERE status_name = 'paid')),
    (3, '2026-05-07', 500.00, (SELECT payment_method_id FROM payment_methods WHERE method_name = 'bank_transfer'), (SELECT payment_status_id FROM payment_statuses WHERE status_name = 'pending')),
    (4, '2026-05-09', 300.00, (SELECT payment_method_id FROM payment_methods WHERE method_name = 'cash'), (SELECT payment_status_id FROM payment_statuses WHERE status_name = 'cancelled'));

SELECT * FROM device_types;
SELECT * FROM employee_positions;
SELECT * FROM order_statuses;
SELECT * FROM payment_methods;
SELECT * FROM payment_statuses;

SELECT * FROM clients;
SELECT * FROM devices;
SELECT * FROM employees;
SELECT * FROM service_categories;
SELECT * FROM repair_services;
SELECT * FROM spare_parts;
SELECT * FROM repair_orders;
SELECT * FROM order_services;
SELECT * FROM order_parts;
SELECT * FROM payments;

SELECT
    ro.order_id,
    c.full_name AS client_name,
    dt.type_name AS device_type,
    CONCAT(d.brand, ' ', d.model) AS device,
    e.full_name AS employee_name,
    ep.position_name,
    os.status_name AS order_status,
    pm.method_name AS payment_method,
    ps.status_name AS payment_status,
    p.amount
FROM repair_orders ro
JOIN clients c ON c.client_id = ro.client_id
JOIN devices d ON d.device_id = ro.device_id
JOIN device_types dt ON dt.device_type_id = d.device_type_id
JOIN employees e ON e.employee_id = ro.employee_id
JOIN employee_positions ep ON ep.position_id = e.position_id
JOIN order_statuses os ON os.status_id = ro.status_id
LEFT JOIN payments p ON p.order_id = ro.order_id
LEFT JOIN payment_methods pm ON pm.payment_method_id = p.payment_method_id
LEFT JOIN payment_statuses ps ON ps.payment_status_id = p.payment_status_id
ORDER BY ro.order_id, p.payment_date;

-- Наступні запити призначені для ручної перевірки обмежень і повинні запускатися окремо.
--
-- INSERT INTO devices (client_id, device_type_id, brand, model, serial_number)
-- VALUES (1, 999, 'Test', 'Unknown Type Device', 'TEST-FK-DEVICE-TYPE');
--
-- INSERT INTO repair_services (category_id, service_name, base_price, description)
-- VALUES (1, 'Тестова послуга з від’ємною ціною', -10.00, 'Перевірка CHECK для base_price.');
--
-- INSERT INTO spare_parts (part_name, manufacturer, unit_price, stock_quantity)
-- VALUES ('Тестова запчастина', 'TestBrand', 100.00, -5);
--
-- INSERT INTO payments (order_id, payment_date, amount, payment_method_id, payment_status_id)
-- VALUES (1, '2026-05-20', -200.00, 1, 1);
--
-- INSERT INTO clients (full_name, phone, email, city, street, building)
-- VALUES ('Тестовий клієнт', '+380000000000', 'ivan.petrenko@example.com', 'Київ', 'Тестова', '1');
```

## Перевірка нормалізованої схеми

`normalized_schema.sql` видаляє старі нормалізовані таблиці у правильному порядку, створює довідникові таблиці, створює основні таблиці з оновленими зовнішніми ключами, додає тестові дані, а також виконує перевірочні `SELECT` і `JOIN`-запити. Це дає змогу перевірити і структуру 3НФ, і коректність зв’язків між довідниками та основними сутностями.

## Скріншоти перевірки роботи

У цьому розділі залишено місця для реальних скриншотів, які додаються після запуску `normalized_schema.sql` у PostgreSQL та відкриття ER-діаграми у draw.io.

![Створення нормалізованої схеми](assets/normalization_schema_created.png)

Після запуску `normalized_schema.sql` у базі даних створюються таблиці нормалізованої схеми, включно з довідниками, основними таблицями та зв’язувальними таблицями.

![Перегляд довідникових таблиць](assets/normalization_reference_tables.png)

Довідникові таблиці містять типи пристроїв, посади працівників, статуси заявок, способи оплати та статуси платежів.

![Перегляд основних даних](assets/normalization_main_data_overview.png)

Основні записи показують клієнтів, їхні пристрої, відповідальних працівників і створені заявки на ремонт.

![Перевірка зв’язків нормалізованої схеми](assets/normalization_join_check.png)

JOIN-запит підтверджує, що заявки коректно пов’язані з клієнтами, пристроями, типами пристроїв, працівниками, посадами, статусами та платежами.

![Нормалізована ER-діаграма](assets/normalization_er_diagram.png)

ER-діаграма показує нормалізовану структуру бази даних, довідникові таблиці та зв’язки між сутностями.

## Висновок

Виконано аналіз функціональних залежностей початкової схеми та перевірено відповідність 1НФ, 2НФ і 3НФ. Повторювані довідникові значення винесено в окремі таблиці, а структуру адреси клієнта зроблено більш атомарною. Підготовлено SQL-скрипт нормалізованої схеми та оновлену ER-діаграму.
