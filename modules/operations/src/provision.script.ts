import { provisionMasterdataSeries } from '@algonova/masterdata';
import { syncSystemDefinitions } from '@algonova/metadata';
import { adminPool, closeAdminPool, COMPANY } from '@algonova/testing';
import { afterAll, it } from 'vitest';
import { provisionOperations } from './index';

// `pnpm db:operations`: gives the three seeded companies their master data series, business lines, stages, renewal and
// scope settings and the commission plan. Safe to run again.
afterAll(closeAdminPool);
it('provisions master data and operations for the seeded companies', async () => {
  for (const id of [COMPANY.sa, COMPANY.jo, COMPANY.om]) {
    await provisionMasterdataSeries(adminPool(), id);
    await provisionOperations(adminPool(), id);
  }
  // The party, deal, agreement, request and job definitions of the screen engine.
  await syncSystemDefinitions(adminPool());
});
