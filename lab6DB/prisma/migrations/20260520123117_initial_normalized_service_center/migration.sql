-- DropForeignKey
ALTER TABLE "devices" DROP CONSTRAINT "fk_devices_client";

-- DropForeignKey
ALTER TABLE "devices" DROP CONSTRAINT "fk_devices_device_type";

-- DropForeignKey
ALTER TABLE "employees" DROP CONSTRAINT "fk_employees_position";

-- DropForeignKey
ALTER TABLE "order_parts" DROP CONSTRAINT "fk_order_parts_order";

-- DropForeignKey
ALTER TABLE "order_parts" DROP CONSTRAINT "fk_order_parts_part";

-- DropForeignKey
ALTER TABLE "order_services" DROP CONSTRAINT "fk_order_services_order";

-- DropForeignKey
ALTER TABLE "order_services" DROP CONSTRAINT "fk_order_services_service";

-- DropForeignKey
ALTER TABLE "payments" DROP CONSTRAINT "fk_payments_method";

-- DropForeignKey
ALTER TABLE "payments" DROP CONSTRAINT "fk_payments_order";

-- DropForeignKey
ALTER TABLE "payments" DROP CONSTRAINT "fk_payments_status";

-- DropForeignKey
ALTER TABLE "repair_orders" DROP CONSTRAINT "fk_repair_orders_client";

-- DropForeignKey
ALTER TABLE "repair_orders" DROP CONSTRAINT "fk_repair_orders_device";

-- DropForeignKey
ALTER TABLE "repair_orders" DROP CONSTRAINT "fk_repair_orders_employee";

-- DropForeignKey
ALTER TABLE "repair_orders" DROP CONSTRAINT "fk_repair_orders_status";

-- DropForeignKey
ALTER TABLE "repair_services" DROP CONSTRAINT "fk_repair_services_category";

-- AddForeignKey
ALTER TABLE "devices" ADD CONSTRAINT "devices_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "clients"("client_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devices" ADD CONSTRAINT "devices_device_type_id_fkey" FOREIGN KEY ("device_type_id") REFERENCES "device_types"("device_type_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employees" ADD CONSTRAINT "employees_position_id_fkey" FOREIGN KEY ("position_id") REFERENCES "employee_positions"("position_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_services" ADD CONSTRAINT "repair_services_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "service_categories"("category_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_orders" ADD CONSTRAINT "repair_orders_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "clients"("client_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_orders" ADD CONSTRAINT "repair_orders_device_id_fkey" FOREIGN KEY ("device_id") REFERENCES "devices"("device_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_orders" ADD CONSTRAINT "repair_orders_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "employees"("employee_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_orders" ADD CONSTRAINT "repair_orders_status_id_fkey" FOREIGN KEY ("status_id") REFERENCES "order_statuses"("status_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_services" ADD CONSTRAINT "order_services_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "repair_orders"("order_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_services" ADD CONSTRAINT "order_services_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "repair_services"("service_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_parts" ADD CONSTRAINT "order_parts_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "repair_orders"("order_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_parts" ADD CONSTRAINT "order_parts_part_id_fkey" FOREIGN KEY ("part_id") REFERENCES "spare_parts"("part_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "repair_orders"("order_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_payment_method_id_fkey" FOREIGN KEY ("payment_method_id") REFERENCES "payment_methods"("payment_method_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_payment_status_id_fkey" FOREIGN KEY ("payment_status_id") REFERENCES "payment_statuses"("payment_status_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- RenameIndex
ALTER INDEX "uq_order_parts_order_part" RENAME TO "order_parts_order_id_part_id_key";

-- RenameIndex
ALTER INDEX "uq_order_services_order_service" RENAME TO "order_services_order_id_service_id_key";
