# Лабораторна робота №6

**Студент:** Манченко Олександр Віталійович  
**Група:** ІО-41  
**Тема:** Міграції бази даних через Prisma

## Предметна область

Система обліку замовлень сервісного центру з ремонту електронної техніки.

## Короткий опис роботи

Для нормалізованої схеми з лабораторної роботи №5 підготовлено Prisma-проєкт, описано моделі у `schema.prisma` та створено початкову міграцію для PostgreSQL. Окремо додано приклад налаштування підключення, службові npm-команди та невеликий скрипт перевірки Prisma Client.

## Структура проєкту

Папка `lab6DB` містить:

- `package.json` — мінімальний Node.js-проєкт із залежностями Prisma та командами для генерації клієнта, міграцій і перевірки.
- `.env.example` — приклад рядка підключення до PostgreSQL без реального пароля.
- `.gitignore` — перелік файлів і папок, які не потрібно додавати до репозиторію.
- `prisma/schema.prisma` — Prisma-схема з описом datasource, generator і моделей нормалізованої бази даних.
- `prisma/migrations/001_initial_normalized_service_center/migration.sql` — початкова міграція створення таблиць і обмежень.
- `prisma/seed.sql` — тестове заповнення таблиць після застосування міграції.
- `scripts/check-client.js` — скрипт перевірки Prisma Client через прості запити до бази даних.
- `assets/` — папка для майбутніх реальних скриншотів перевірки роботи.

## Опис Prisma-схеми

Файл `schema.prisma` містить блоки `generator` і `datasource`, а також моделі для всіх таблиць нормалізованої схеми. Для відповідності PostgreSQL-таблицям використано `@@map` для назв таблиць у `snake_case` і `@map` для полів, які в Prisma записані у `camelCase`.

У схемі можна виділити кілька груп моделей:

- довідникові моделі: `DeviceType`, `EmployeePosition`, `OrderStatus`, `PaymentMethod`, `PaymentStatus`;
- основні сутності: `Client`, `Device`, `Employee`, `ServiceCategory`, `RepairService`, `SparePart`, `RepairOrder`;
- зв’язувальні таблиці: `OrderService`, `OrderPart`;
- платіжні моделі: `PaymentMethod`, `PaymentStatus`, `Payment`.

У моделюванні використано:

- `@id` для первинних ключів;
- `@default(autoincrement())` для ідентифікаторів;
- `@relation` для зовнішніх ключів і зв’язків між моделями;
- `@unique` для унікальних полів, наприклад `email` або `serialNumber`;
- `@@unique` для складених обмежень у `OrderService` та `OrderPart`;
- `@@map` і `@map` для узгодження назв Prisma-моделей із реальною структурою PostgreSQL.

## Міграція бази даних

Файл `prisma/migrations/001_initial_normalized_service_center/migration.sql` створює нормалізовану схему бази даних без тестових даних. У ньому визначено таблиці, первинні ключі, зовнішні ключі, унікальні обмеження та `CHECK`-обмеження для цін, кількості, сум платежів і коректності дати завершення заявки.

## Налаштування підключення до PostgreSQL

Реальний файл `.env` не додається до проєкту, а приклад зберігається у `.env.example`. Це дозволяє показати формат підключення без збереження локальних облікових даних у репозиторії.

Приклад значення `DATABASE_URL`:

```env
DATABASE_URL="postgresql://postgres:password@localhost:5432/service_center_lab6?schema=public"
```

## Команди для запуску

Для роботи з проєктом можна використовувати такі команди:

```powershell
npm install
copy .env.example .env
npx prisma generate
npx prisma migrate dev --name initial_normalized_service_center
npm run db:seed
npx prisma studio
npm run check
```

Для Windows PowerShell також зручно використовувати:

```powershell
Copy-Item .env.example .env
```

Файл `.env` створюється локально перед запуском, але не повинен зберігатися в репозиторії.

## Перевірка роботи Prisma Client

Перед запуском `scripts/check-client.js` виконується команда `npm run db:seed`, щоб у базі вже були тестові записи для перевірки. Після цього скрипт виконує підключення через Prisma Client, підраховує кількість клієнтів, заявок і платежів, а також читає одну заявку разом із пов’язаними даними клієнта, пристрою, типу пристрою, працівника та статусу. Це дозволяє швидко перевірити, що Prisma-моделі та зв’язки працюють коректно після застосування міграції й наповнення бази даних.

## schema.prisma

```prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model Client {
  clientId     Int           @id @default(autoincrement()) @map("client_id")
  fullName     String        @map("full_name") @db.VarChar(150)
  phone        String        @db.VarChar(20)
  email        String        @unique @db.VarChar(120)
  city         String        @db.VarChar(100)
  street       String        @db.VarChar(120)
  building     String        @db.VarChar(20)
  devices      Device[]
  repairOrders RepairOrder[]

  @@map("clients")
}

model DeviceType {
  deviceTypeId Int      @id @default(autoincrement()) @map("device_type_id")
  typeName     String   @unique @map("type_name") @db.VarChar(50)
  devices      Device[]

  @@map("device_types")
}

model Device {
  deviceId      Int           @id @default(autoincrement()) @map("device_id")
  clientId      Int           @map("client_id")
  deviceTypeId  Int           @map("device_type_id")
  brand         String        @db.VarChar(80)
  model         String        @db.VarChar(100)
  serialNumber  String        @unique @map("serial_number") @db.VarChar(100)
  client        Client        @relation(fields: [clientId], references: [clientId])
  deviceType    DeviceType    @relation(fields: [deviceTypeId], references: [deviceTypeId])
  repairOrders  RepairOrder[]

  @@map("devices")
}

model EmployeePosition {
  positionId   Int        @id @default(autoincrement()) @map("position_id")
  positionName String     @unique @map("position_name") @db.VarChar(80)
  employees    Employee[]

  @@map("employee_positions")
}

model Employee {
  employeeId    Int              @id @default(autoincrement()) @map("employee_id")
  fullName      String           @map("full_name") @db.VarChar(150)
  positionId    Int              @map("position_id")
  phone         String           @db.VarChar(20)
  email         String           @unique @db.VarChar(120)
  position      EmployeePosition @relation(fields: [positionId], references: [positionId])
  repairOrders  RepairOrder[]

  @@map("employees")
}

model ServiceCategory {
  categoryId     Int             @id @default(autoincrement()) @map("category_id")
  categoryName   String          @unique @map("category_name") @db.VarChar(100)
  description    String?
  repairServices RepairService[]

  @@map("service_categories")
}

model RepairService {
  serviceId      Int             @id @default(autoincrement()) @map("service_id")
  categoryId     Int             @map("category_id")
  serviceName    String          @unique @map("service_name") @db.VarChar(120)
  basePrice      Decimal         @map("base_price") @db.Decimal(10, 2)
  description    String?
  category       ServiceCategory @relation(fields: [categoryId], references: [categoryId])
  orderServices  OrderService[]

  @@map("repair_services")
}

model SparePart {
  partId        Int         @id @default(autoincrement()) @map("part_id")
  partName      String      @unique @map("part_name") @db.VarChar(120)
  manufacturer  String      @db.VarChar(120)
  unitPrice     Decimal     @map("unit_price") @db.Decimal(10, 2)
  stockQuantity Int         @default(0) @map("stock_quantity")
  orderParts    OrderPart[]

  @@map("spare_parts")
}

model OrderStatus {
  statusId     Int           @id @default(autoincrement()) @map("status_id")
  statusName   String        @unique @map("status_name") @db.VarChar(30)
  repairOrders RepairOrder[]

  @@map("order_statuses")
}

model RepairOrder {
  orderId             Int            @id @default(autoincrement()) @map("order_id")
  clientId            Int            @map("client_id")
  deviceId            Int            @map("device_id")
  employeeId          Int            @map("employee_id")
  statusId            Int            @map("status_id")
  problemDescription  String         @map("problem_description")
  createdAt           DateTime       @default(now()) @map("created_at") @db.Timestamp(6)
  completedAt         DateTime?      @map("completed_at") @db.Timestamp(6)
  client              Client         @relation(fields: [clientId], references: [clientId])
  device              Device         @relation(fields: [deviceId], references: [deviceId])
  employee            Employee       @relation(fields: [employeeId], references: [employeeId])
  status              OrderStatus    @relation(fields: [statusId], references: [statusId])
  orderServices       OrderService[]
  orderParts          OrderPart[]
  payments            Payment[]

  @@map("repair_orders")
}

model OrderService {
  orderServiceId Int           @id @default(autoincrement()) @map("order_service_id")
  orderId        Int           @map("order_id")
  serviceId      Int           @map("service_id")
  quantity       Int           @default(1)
  actualPrice    Decimal       @map("actual_price") @db.Decimal(10, 2)
  order          RepairOrder   @relation(fields: [orderId], references: [orderId])
  service        RepairService @relation(fields: [serviceId], references: [serviceId])

  @@unique([orderId, serviceId])
  @@map("order_services")
}

model OrderPart {
  orderPartId Int         @id @default(autoincrement()) @map("order_part_id")
  orderId     Int         @map("order_id")
  partId      Int         @map("part_id")
  quantity    Int         @default(1)
  actualPrice Decimal     @map("actual_price") @db.Decimal(10, 2)
  order       RepairOrder @relation(fields: [orderId], references: [orderId])
  part        SparePart   @relation(fields: [partId], references: [partId])

  @@unique([orderId, partId])
  @@map("order_parts")
}

model PaymentMethod {
  paymentMethodId Int       @id @default(autoincrement()) @map("payment_method_id")
  methodName      String    @unique @map("method_name") @db.VarChar(30)
  payments        Payment[]

  @@map("payment_methods")
}

model PaymentStatus {
  paymentStatusId Int       @id @default(autoincrement()) @map("payment_status_id")
  statusName      String    @unique @map("status_name") @db.VarChar(20)
  payments        Payment[]

  @@map("payment_statuses")
}

model Payment {
  paymentId        Int           @id @default(autoincrement()) @map("payment_id")
  orderId          Int           @map("order_id")
  paymentDate      DateTime      @map("payment_date") @db.Date
  amount           Decimal       @db.Decimal(10, 2)
  paymentMethodId  Int           @map("payment_method_id")
  paymentStatusId  Int           @map("payment_status_id")
  order            RepairOrder   @relation(fields: [orderId], references: [orderId])
  paymentMethod    PaymentMethod @relation(fields: [paymentMethodId], references: [paymentMethodId])
  paymentStatus    PaymentStatus @relation(fields: [paymentStatusId], references: [paymentStatusId])

  @@map("payments")
}
```

## migration.sql

```sql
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
```

## check-client.js

```javascript
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

async function main() {
  const clientCount = await prisma.client.count();
  const repairOrderCount = await prisma.repairOrder.count();
  const paymentCount = await prisma.payment.count();

  console.log('Clients:', clientCount);
  console.log('Repair orders:', repairOrderCount);
  console.log('Payments:', paymentCount);

  const sampleOrder = await prisma.repairOrder.findFirst({
    orderBy: {
      orderId: 'asc'
    },
    select: {
      orderId: true,
      problemDescription: true,
      createdAt: true,
      client: {
        select: {
          fullName: true,
          email: true
        }
      },
      device: {
        select: {
          brand: true,
          model: true,
          serialNumber: true,
          deviceType: {
            select: {
              typeName: true
            }
          }
        }
      },
      employee: {
        select: {
          fullName: true,
          position: {
            select: {
              positionName: true
            }
          }
        }
      },
      status: {
        select: {
          statusName: true
        }
      }
    }
  });

  console.log('Sample repair order:');
  console.log(JSON.stringify(sampleOrder, null, 2));
}

main()
  .catch(async (error) => {
    console.error('Prisma check failed:', error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
```

## Скріншоти перевірки роботи

![Структура Prisma-проєкту](assets/prisma_project_structure.png)

Структура папки показує файл `schema.prisma`, папку `migrations`, `package.json`, скрипт перевірки та `assets`.

![Генерація Prisma Client](assets/prisma_client_generation.png)

Команда `npx prisma generate` створює Prisma Client для роботи з моделями бази даних.

![Застосування початкової міграції](assets/prisma_initial_migration_apply.png)

Команда `npx prisma migrate dev` створює таблиці PostgreSQL відповідно до `migration.sql`.

![Перегляд таблиць у Prisma Studio](assets/prisma_studio_tables.png)

Prisma Studio відкриває створені моделі та дозволяє переглянути таблиці бази даних.

![Перевірка через Prisma Client](assets/prisma_client_check_script.png)

Скрипт `check-client.js` виконує запити через Prisma Client і показує результат перевірки зв’язків.

## Висновок

Підготовлено Prisma-схему для нормалізованої бази даних сервісного центру та створено початкову міграцію PostgreSQL. Описано приклад налаштування підключення й додано скрипт перевірки Prisma Client. Проєкт готовий до запуску міграцій і подальшої роботи з базою даних.
