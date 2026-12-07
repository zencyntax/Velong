import 'dotenv/config';
import { z } from 'zod';

const envSchema = z.object({
  PORT: z.coerce.number().int().positive().default(3000),
  DATABASE_URL: z
    .string()
    .default('postgresql://velo:velo_password@localhost:5432/velo_db?schema=public'),
  JWT_SECRET: z
    .string()
    .min(16)
    .default('velo-dev-secret-change-in-production-32ch'),
  JWT_EXPIRES_IN: z.string().default('7d'),
  USE_MEMORY_STORE: z
    .string()
    .optional()
    .transform((v) => v === 'true'),
});

export const env = envSchema.parse(process.env);
