import { PrismaClient } from '@prisma/client';

import { createApp } from './app.js';
import { env } from './config/env.js';
import { InMemoryStore } from './store/inMemoryStore.js';
import { PrismaStore } from './store/prismaStore.js';

async function bootstrap() {
  let store;
  let prisma: PrismaClient | null = null;

  if (env.USE_MEMORY_STORE) {
    store = new InMemoryStore(true);
  } else {
    prisma = new PrismaClient();
    await prisma.$connect();
    store = new PrismaStore(prisma);
  }

  const app = createApp(store);
  const server = app.listen(env.PORT, () => {
    console.log(
      `Velo backend listening on http://localhost:${env.PORT} (store: ${store.mode})`,
    );
  });

  const shutdown = async () => {
    server.close();
    if (prisma) {
      await prisma.$disconnect();
    }
    process.exit(0);
  };

  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);
}

bootstrap().catch((err) => {
  console.error('Failed to start Velo backend:', err);
  process.exit(1);
});
