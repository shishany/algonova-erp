import { defineConfig } from 'vitest/config';

// `pnpm db:engine`: a one-off provisioning run (it needs the TypeScript packages, so it runs through vitest).
export default defineConfig({
  test: { include: ['modules/sample-purchasing/src/provision.script.ts'], testTimeout: 60_000 },
});
