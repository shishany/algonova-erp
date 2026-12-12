import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';
import { groupFigures, workspaceFigures, type GroupFigures, type WorkspaceFigures } from '@algonova/finance';

// The finance workspace's figures, read with the caller's rights (finance-workspace.md §3.1, §8). Plain data only.
type Client = Parameters<typeof workspaceFigures>[0];

export async function loadWorkspace(actor: Actor, companyId: string): Promise<WorkspaceFigures> {
  return withActor(getPool(), actor, companyId, (c) => workspaceFigures(c as unknown as Client, companyId));
}

export async function loadGroup(actor: Actor, parentId: string): Promise<GroupFigures> {
  return withActor(getPool(), actor, parentId, (c) => groupFigures(c as unknown as Client, parentId));
}
