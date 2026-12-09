import { defineConfig } from 'vitest/config';

// `pnpm db:operations`: a one-off provisioning run (it needs the TypeScript packages, so it runs through vitest).
export default defineConfig({
  test: { include: ['modules/operations/src/provision.script.ts'], testTimeout: 60_000 },
});
