import 'dotenv/config';
import { PrismaClient, SportType } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  const passwordHash = await bcrypt.hash('password123', 10);

  const squadJkt = await prisma.squad.upsert({
    where: { inviteCode: 'VELO-2026' },
    update: {},
    create: {
      id: 'squad-jkt',
      name: 'Velo Runners JKT',
      inviteCode: 'VELO-2026',
      weeklyGoalPoints: 2500,
    },
  });

  await prisma.squad.upsert({
    where: { inviteCode: 'PAGI-901' },
    update: {},
    create: {
      id: 'squad-pagi',
      name: 'Tim Pagi Sehat',
      inviteCode: 'PAGI-901',
      weeklyGoalPoints: 1800,
    },
  });

  const raka = await prisma.user.upsert({
    where: { email: 'raka.pratama@velo.id' },
    update: {},
    create: {
      id: 'user-raka',
      name: 'Raka Pratama',
      email: 'raka.pratama@velo.id',
      passwordHash,
      hydrationGoalMl: 2000,
      stepsGoal: 8000,
      streakDays: 7,
      coins: 340,
      streakFreezeCount: 2,
      hasCompletedInitialGoals: true,
      squadId: squadJkt.id,
    },
  });

  const nadia = await prisma.user.upsert({
    where: { email: 'nadia@velo.id' },
    update: {},
    create: {
      id: 'm-nadia',
      name: 'Nadia Kusuma',
      email: 'nadia@velo.id',
      passwordHash,
      hasCompletedInitialGoals: true,
      squadId: squadJkt.id,
    },
  });

  const now = new Date();
  await prisma.activitySession.upsert({
    where: { id: 'act-1' },
    update: {},
    create: {
      id: 'act-1',
      userId: raka.id,
      sportType: SportType.run,
      title: 'Lari Pagi GBK',
      notes: 'Pace stabil, cuaca cerah.',
      startedAt: new Date(now.getTime() - 27 * 3600 * 1000),
      durationSeconds: 1840,
      distanceKm: 5.24,
      calories: 368,
      routePointsJson: [
        { lat: -6.2146, lng: 106.8205 },
        { lat: -6.2122, lng: 106.8213 },
        { lat: -6.2098, lng: 106.8221 },
        { lat: -6.2082, lng: 106.8240 },
      ],
    },
  });

  await prisma.activitySession.upsert({
    where: { id: 'act-nadia-1' },
    update: {},
    create: {
      id: 'act-nadia-1',
      userId: nadia.id,
      sportType: SportType.run,
      title: 'Interval 6K Kemang',
      notes: 'Sprint 400m x 6.',
      startedAt: new Date(now.getTime() - 2 * 3600 * 1000),
      durationSeconds: 1980,
      distanceKm: 6.1,
      calories: 420,
      routePointsJson: [
        { lat: -6.261, lng: 106.814 },
        { lat: -6.259, lng: 106.817 },
      ],
    },
  });

  console.log('Seeded Velo PostgreSQL database.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
