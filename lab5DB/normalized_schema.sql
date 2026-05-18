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

-- ============================================================
-- Перевірочні запити для нормалізованої схеми
-- ============================================================

-- Перегляд створених таблиць нормалізованої схеми.
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- Перегляд довідникових значень.
SELECT 'device_types' AS table_group, type_name AS value FROM device_types
UNION ALL
SELECT 'employee_positions', position_name FROM employee_positions
UNION ALL
SELECT 'order_statuses', status_name FROM order_statuses
UNION ALL
SELECT 'payment_methods', method_name FROM payment_methods
UNION ALL
SELECT 'payment_statuses', status_name FROM payment_statuses
ORDER BY table_group, value;

-- Перегляд основних записів бази даних.
SELECT
    c.client_id,
    c.full_name AS client_name,
    c.city,
    dt.type_name AS device_type,
    d.brand,
    d.model,
    e.full_name AS employee_name,
    ro.order_id
FROM clients c
LEFT JOIN devices d ON d.client_id = c.client_id
LEFT JOIN device_types dt ON dt.device_type_id = d.device_type_id
LEFT JOIN repair_orders ro ON ro.client_id = c.client_id
LEFT JOIN employees e ON e.employee_id = ro.employee_id
ORDER BY c.client_id, ro.order_id;

-- Перевірка зв’язків між основними та довідниковими таблицями.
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
