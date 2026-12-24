import { defineConfig } from 'vitest/config';

// `pnpm db:demo-hr`: a one-off run that adds the small People demo dataset (needs the TypeScript packages, so it runs through vitest).
export default defineConfig({
  test: { include: ['modules/hr/src/demo.script.ts'], testTimeout: 120_000 },
});
