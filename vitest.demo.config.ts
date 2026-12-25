import { defineConfig } from 'vitest/config';

// `pnpm db:demo`: a one-off run that adds the small demo dataset (needs the TypeScript packages, so it runs through vitest).
export default defineConfig({
  test: { include: ['modules/finance/src/demo.script.ts'], testTimeout: 120_000 },
});
