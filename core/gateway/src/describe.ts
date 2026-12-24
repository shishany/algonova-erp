import { z } from 'zod';
import type { Registry } from './exposure';

/** The API description generated from the registry (§4.9, §4.14): one entry per exposed command, in both languages. */
export interface ApiDescription {
  version: 'v1';
  commands: {
    name: string;
    method: 'POST';
    path: string;
    summary: { en: string; ar: string };
    agent: boolean;
    cost: number;
    input: unknown;
  }[];
}

export function describeApi(registry: Registry): ApiDescription {
  const commands = [...registry.exposed.values()]
    .map((e) => {
      let input: unknown = {};
      try {
        input = z.toJSONSchema(e.command.schema as unknown as z.ZodType, { unrepresentable: 'any' });
      } catch {
        input = {};
      }
      return {
        name: e.command.name,
        method: 'POST' as const,
        path: `/v1/${e.command.name.split('.').join('/')}`,
        summary: { en: e.summaryEn, ar: e.summaryAr },
        agent: e.agent,
        cost: e.cost,
        input,
      };
    })
    .sort((a, b) => (a.name < b.name ? -1 : 1));
  return { version: 'v1', commands };
}
