import { adminPool, closeAdminPool, COMPANY } from '@algonova/testing';
import { afterAll, it } from 'vitest';
import { provisionEngine } from './index';

// `pnpm db:engine`: syncs the system definitions into the local database and gives the three seeded companies their
// pre-delivered workflows, notification defaults and the sample numbering series. Safe to run again.
afterAll(closeAdminPool);
it('provisions the engine for the seeded companies', async () => {
  await provisionEngine(adminPool(), [COMPANY.sa, COMPANY.jo, COMPANY.om]);
});
