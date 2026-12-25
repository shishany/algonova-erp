import { buildRegistry, commandsIn } from '@algonova/gateway';
import * as masterdata from '@algonova/masterdata';

// Every module whose commands may be offered to the outside is listed here once. A command is still reachable only if its
// own definition carries an `api` entry (closed by default), so adding a module here exposes nothing by itself.
export const registry = buildRegistry(commandsIn(masterdata));
