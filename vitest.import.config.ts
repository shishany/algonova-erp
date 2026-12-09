import { defineConfig } from 'vitest/config';

// `pnpm db:import-tracker`: imports the old system's export into the LOCAL database (see the script for the rules).
export default defineConfig({
  test: { include: ['modules/operations/src/tracker-import.script.ts'], testTimeout: 600_000 },
});
