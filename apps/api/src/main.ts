import { pepperFromEnv } from '@algonova/gateway';
import { getPool } from '@algonova/kernel';
import { registry } from './registry';
import { buildServer } from './server';

// `pnpm --filter @algonova/api start`: needs DATABASE_URL and API_KEY_PEPPER; the port is API_PORT (default 4000), bound to
// the local machine unless API_HOST says otherwise (ADR-0001: nothing is deployed to a cloud).
const app = buildServer({ pool: getPool(), registry, pepper: pepperFromEnv() });
await app.listen({ port: Number(process.env.API_PORT ?? 4000), host: process.env.API_HOST ?? '127.0.0.1' });
