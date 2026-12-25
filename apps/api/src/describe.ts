import { describeApi } from '@algonova/gateway';
import { registry } from './registry';

// `pnpm --filter @algonova/api describe`: prints the generated API description (the build compares it with the last one).
process.stdout.write(`${JSON.stringify(describeApi(registry), null, 2)}\n`);
