import { defineConfig } from 'vitest/config';

// `pnpm test:print`: render checks that need Chrome or Edge (golden page images, PDF output). Not part of `pnpm test`,
// because page images differ a little between machines; the golden HTML checks in `pnpm test` run everywhere.
export default defineConfig({
  test: {
    include: ['core/**/src/**/*.print.test.ts', 'modules/**/src/**/*.print.test.ts'],
    exclude: ['**/node_modules/**'],
    fileParallelism: false,
    testTimeout: 60_000,
    hookTimeout: 60_000,
  },
});
