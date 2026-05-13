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
