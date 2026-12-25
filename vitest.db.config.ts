import { defineConfig } from 'vitest/config';

// `pnpm test:db`: runs against the local Supabase after `pnpm db:reset`. Files run one at a time: they share the database.
export default defineConfig({
  test: {
    include: [
      'packages/testing/src/**/*.db.test.ts',
      'modules/**/src/**/*.db.test.ts',
      'core/**/src/**/*.db.test.ts',
      'apps/**/src/**/*.db.test.ts',
    ],
    exclude: ['**/node_modules/**'],
    fileParallelism: false,
    testTimeout: 30_000,
    hookTimeout: 60_000,
  },
});
