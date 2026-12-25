import pixelmatch from 'pixelmatch';
import { PNG } from 'pngjs';

// The visual difference of two page images (report-designer.md §4.3 step 4): changed pixels in red over a faded copy
// of the new page, and the share of pixels that differ. Pages of different height are compared on the larger canvas.

function padded(src: PNG, width: number, height: number): PNG {
  if (src.width === width && src.height === height) return src;
  const out = new PNG({ width, height });
  out.data.fill(255);
  PNG.bitblt(src, out, 0, 0, src.width, src.height, 0, 0);
  return out;
}

export function diffImages(oldPng: Buffer, newPng: Buffer): { png: Buffer; ratio: number } {
  const a = PNG.sync.read(oldPng);
  const b = PNG.sync.read(newPng);
  const width = Math.max(a.width, b.width);
  const height = Math.max(a.height, b.height);
  const pa = padded(a, width, height);
  const pb = padded(b, width, height);
  const out = new PNG({ width, height });
  const changed = pixelmatch(pa.data, pb.data, out.data, width, height, {
    threshold: 0.1,
    diffColor: [200, 30, 30],
    alpha: 0.3,
  });
  return { png: PNG.sync.write(out), ratio: changed / (width * height) };
}
