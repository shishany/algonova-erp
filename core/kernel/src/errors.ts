/** The ways a command refuses. Each maps to a result code and is written to the command log with its reason. */
export class CommandError extends Error {
  constructor(
    readonly code: 'validation' | 'forbidden' | 'conflict' | 'not_found' | 'failed',
    message: string,
    readonly details?: unknown,
  ) {
    super(message);
    this.name = 'CommandError';
  }
}

/** Another user changed the record since it was read. */
export class VersionConflictError extends CommandError {
  constructor(
    readonly expected: number,
    readonly changedBy: string | null,
    readonly changedAt: string | null,
  ) {
    super('conflict', 'The record was changed by someone else', { expected, changedBy, changedAt });
  }
}
