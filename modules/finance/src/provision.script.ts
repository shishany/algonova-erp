import { syncSystemDefinitions } from '@algonova/metadata';
import { adminPool, closeAdminPool, COMPANY } from '@algonova/testing';
import { afterAll, it } from 'vitest';
import { provisionFinance } from './index';

// `pnpm db:finance`: gives the three seeded companies the chart template, journal types, numbering series, posting rules,
// dated settings and two fiscal years. Safe to run again.
afterAll(closeAdminPool);
it('provisions finance for the seeded companies', async () => {
  for (const id of [COMPANY.sa, COMPANY.jo, COMPANY.om]) await provisionFinance(adminPool(), id);
  // The invoice and journal entry definitions of the screen engine.
  await syncSystemDefinitions(adminPool());
});
