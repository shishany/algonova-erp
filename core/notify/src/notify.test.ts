import { describe, expect, it } from 'vitest';
import { quietUntil, renderTemplate } from './engine';

const ctx = (hidden: string[] = []) => ({
  record: { title: 'Laptops', secret: '42', empty: '' },
  hidden: new Set(hidden),
  recipient: { name: 'Huda' },
  link: 'https://app.local/x',
});

describe('templates', () => {
  it('fills record fields, the recipient name and the link', () => {
    expect(renderTemplate('Hi {{recipient.name}}: {{record.title}} {{link}}', ctx())).toBe(
      'Hi Huda: Laptops https://app.local/x',
    );
  });
  it('shows a dash for a field the recipient may not see, an empty field and an unknown placeholder', () => {
    expect(
      renderTemplate('{{record.secret}}|{{record.empty}}|{{record.nope}}|{{what.ever}}', ctx(['secret'])),
    ).toBe('—|—|—|—');
  });
});

describe('quiet hours (Riyadh, UTC+3)', () => {
  const quiet = { from: 22 * 60, to: 7 * 60, days: [5] };
  it('is not quiet at midday on a working day (Sunday 12:00 Riyadh)', () => {
    expect(quietUntil(quiet, new Date('2026-12-13T09:00:00Z'))).toBeNull();
  });
  it('holds a message sent at 23:00 Riyadh until 07:00', () => {
    const until = quietUntil(quiet, new Date('2026-12-13T20:00:00Z'))!;
    expect(until.toISOString()).toBe('2026-12-14T04:00:00.000Z'); // 07:00 Riyadh
  });
  it('holds everything on Friday until Saturday 07:00 Riyadh', () => {
    const until = quietUntil(quiet, new Date('2026-12-11T09:00:00Z'))!; // Friday noon Riyadh
    expect(until.toISOString()).toBe('2026-12-12T04:00:00.000Z'); // Saturday 07:00 Riyadh
  });
});
