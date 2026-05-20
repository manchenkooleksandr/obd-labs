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
