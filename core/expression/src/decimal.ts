/** Exact decimals (CLAUDE.md rule 5): a bigint with a fixed scale of 18 digits. Never a float. */
const SCALE = 18;
const ONE = 10n ** BigInt(SCALE);

export class Decimal {
  private constructor(readonly units: bigint) {}

  static parse(text: string): Decimal {
    const m = /^(-?)(\d+)(?:\.(\d+))?$/.exec(text.trim());
    if (!m) throw new Error(`Not a decimal: ${text}`);
    const frac = (m[3] ?? '').padEnd(SCALE, '0').slice(0, SCALE);
    const units = BigInt(m[2]!) * ONE + BigInt(frac || '0');
    return new Decimal(m[1] === '-' ? -units : units);
  }
  static from(value: string | number | bigint | Decimal): Decimal {
    if (value instanceof Decimal) return value;
    if (typeof value === 'bigint') return new Decimal(value * ONE);
    if (typeof value === 'number') {
      if (!Number.isFinite(value)) throw new Error('Not a finite number');
      return Decimal.parse(Number.isInteger(value) ? String(value) : value.toFixed(SCALE));
    }
    return Decimal.parse(value);
  }
  static readonly ZERO = new Decimal(0n);

  add(o: Decimal): Decimal {
    return new Decimal(this.units + o.units);
  }
  sub(o: Decimal): Decimal {
    return new Decimal(this.units - o.units);
  }
  mul(o: Decimal): Decimal {
    return new Decimal((this.units * o.units) / ONE);
  }
  div(o: Decimal): Decimal {
    if (o.units === 0n) throw new Error('Division by zero');
    return new Decimal((this.units * ONE) / o.units);
  }
  cmp(o: Decimal): -1 | 0 | 1 {
    return this.units < o.units ? -1 : this.units > o.units ? 1 : 0;
  }
  /** Rounds half away from zero to `places` digits. */
  round(places: number): Decimal {
    const drop = 10n ** BigInt(SCALE - Math.max(0, Math.min(SCALE, places)));
    const half = drop / 2n;
    const abs = this.units < 0n ? -this.units : this.units;
    const rounded = ((abs + half) / drop) * drop;
    return new Decimal(this.units < 0n ? -rounded : rounded);
  }
  toString(): string {
    const neg = this.units < 0n;
    const abs = neg ? -this.units : this.units;
    const int = abs / ONE;
    const frac = (abs % ONE).toString().padStart(SCALE, '0').replace(/0+$/, '');
    return `${neg ? '-' : ''}${int}${frac ? `.${frac}` : ''}`;
  }
}
