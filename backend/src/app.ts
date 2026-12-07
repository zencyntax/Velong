import cors from 'cors';
import express, { type Express } from 'express';
import helmet from 'helmet';
import morgan from 'morgan';

import { errorHandler } from './middleware/errorHandler.js';
import { createActivityRouter } from './routes/activityRoutes.js';
import { createAuthRouter } from './routes/authRoutes.js';
import { createHabitRouter } from './routes/habitRoutes.js';
import { createSquadRouter } from './routes/squadRoutes.js';
import { createUserRouter } from './routes/userRoutes.js';
import type { VeloStore } from './store/veloStore.js';

export function createApp(store: VeloStore, enableLogger = true): Express {
  const app = express();

  app.use(helmet());
  app.use(cors());
  app.use(express.json({ limit: '2mb' }));
  if (enableLogger) {
    app.use(morgan('dev'));
  }

  app.get('/health', (_req, res) => {
    res.json({
      status: 'ok',
      service: 'velo-backend',
      database: store.mode,
    });
  });

  app.use('/api/auth', createAuthRouter(store));
  app.use('/api/users', createUserRouter(store));
  app.use('/api/habits', createHabitRouter(store));
  app.use('/api/activities', createActivityRouter(store));
  app.use('/api/squads', createSquadRouter(store));

  app.use(errorHandler);
  return app;
}
