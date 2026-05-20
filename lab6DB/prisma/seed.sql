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
