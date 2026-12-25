import { defineConfig } from 'vitest/config';

// `pnpm test`: fast tests with no database. Database tests are named *.db.test.ts and run with `pnpm test:db`.
export default defineConfig({
  test: {
    include: [
      'packages/**/src/**/*.test.ts',
      'apps/**/src/**/*.test.ts',
      'core/**/src/**/*.test.ts',
      'modules/**/src/**/*.test.ts',
    ],
    exclude: ['**/node_modules/**', '**/.next/**', '**/*.db.test.ts', '**/*.print.test.ts'],
  },
});
