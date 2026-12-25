import { createHash } from 'node:crypto';
import { existsSync, readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { FONT_FACES } from './compile';

// The bundled fonts and brand images (report-designer.md §4.4 step 2). They live with the design system
// (`packages/ui`), already under the SIL Open Font License (see `packages/ui/fonts/OFL-*.txt`); a template cannot load
// another font. The bundle version is recorded with every render so a reprint uses the same shaping.

let root: string | null = null;
/** The repository root: the nearest folder up from the working directory that holds `pnpm-workspace.yaml`. */
export function repoRoot(): string {
  if (root) return root;
  let dir = resolve(process.cwd());
  for (let i = 0; i < 8; i++) {
    if (existsSync(join(dir, 'pnpm-workspace.yaml'))) return (root = dir);
    const up = dirname(dir);
    if (up === dir) break;
    dir = up;
  }
  throw new Error('Cannot find the repository root (pnpm-workspace.yaml) to load fonts and brand images');
}

const cache = new Map<string, string>();
function dataUri(path: string, mime: string): string {
  const hit = cache.get(path);
  if (hit) return hit;
  const uri = `data:${mime};base64,${readFileSync(path).toString('base64')}`;
  cache.set(path, uri);
  return uri;
}

const IMAGES: Record<string, string> = {
  logo: 'algonova-logo.png',
  logo_white: 'algonova-logo-white.png',
  mark: 'algonova-mark.png',
};

/** Replaces the `font:` and `asset:` placeholders the compiler leaves with embedded data. */
export function inlineAssets(html: string): string {
  const fonts = join(repoRoot(), 'packages/ui/fonts');
  const brand = join(repoRoot(), 'packages/ui/brand');
  return html
    .replace(
      /url\(font:([A-Za-z0-9-]+)\)/g,
      (_m, name: string) => `url(${dataUri(join(fonts, `${name}.woff2`), 'font/woff2')})`,
    )
    .replace(/src="asset:([a-z_]+)"/g, (_m, name: string) => {
      const file = IMAGES[name];
      if (!file) throw new Error(`Unknown brand image ${name}`);
      return `src="${dataUri(join(brand, file), 'image/png')}"`;
    });
}

let bundle: string | null = null;
/** A short hash of the font files in use; recorded with each render. */
export function fontBundleVersion(): string {
  if (bundle) return bundle;
  const h = createHash('sha256');
  for (const f of FONT_FACES)
    h.update(readFileSync(join(repoRoot(), 'packages/ui/fonts', `${f.file}.woff2`)));
  return (bundle = `plex-${h.digest('hex').slice(0, 12)}`);
}
