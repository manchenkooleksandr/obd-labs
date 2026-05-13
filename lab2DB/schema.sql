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
