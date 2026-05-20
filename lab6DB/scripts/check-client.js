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
