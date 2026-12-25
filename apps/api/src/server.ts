import {
  MemoryFailureLock,
  MemoryRateLimiter,
  createGate,
  type FailureLock,
  type RateLimiter,
  type Registry,
} from '@algonova/gateway';
import Fastify, { type FastifyInstance } from 'fastify';
import type pg from 'pg';

export interface ServerOptions {
  pool: pg.Pool;
  registry: Registry;
  pepper: string;
  limiter?: RateLimiter;
  lock?: FailureLock;
  now?: () => number;
}

/**
 * The door: `/v1/<module>/<object>/<action>`. All decisions are the gate's; this file only carries a request in and the
 * answer out. No CORS plugin is registered, so no cross-origin header is ever sent (a key is for servers).
 */
export function buildServer(options: ServerOptions): FastifyInstance {
  const app = Fastify({ logger: false, bodyLimit: 1_000_000, trustProxy: false });
  const gate = createGate({
    pool: options.pool,
    registry: options.registry,
    pepper: options.pepper,
    limiter: options.limiter ?? new MemoryRateLimiter(),
    lock: options.lock ?? new MemoryFailureLock(),
    now: options.now,
  });
  app.get('/healthz', () => ({ ok: true }));
  app.all('/v1/*', async (req, reply) => {
    const res = await gate({
      method: req.method,
      path: req.url.split('?')[0] ?? '',
      headers: req.headers,
      body: req.body,
      ip: req.ip,
    });
    reply.status(res.status).headers(res.headers).header('cache-control', 'no-store');
    return res.body;
  });
  app.setNotFoundHandler((req, reply) => {
    reply.status(404).send({ error: { code: 'not_found', status: 404, retryable: false } });
  });
  return app;
}
