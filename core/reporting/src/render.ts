import { existsSync } from 'node:fs';
import puppeteer, { type Browser, type Page } from 'puppeteer-core';
import { inlineAssets } from './assets';

// The render service (report-designer.md §4.4): HTML to PDF with a headless browser. The page has no network access
// (every request that is not embedded data is refused), the template carries no script, and a render has a time limit.

export class RenderError extends Error {
  constructor(
    public readonly code: 'no_browser' | 'timeout' | 'failed',
    message: string,
  ) {
    super(message);
  }
}

const CANDIDATES = [
  process.env.PRINT_BROWSER_PATH,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Microsoft/Edge/Application/msedge.exe',
  '/usr/bin/google-chrome',
  '/usr/bin/google-chrome-stable',
  '/usr/bin/chromium',
  '/usr/bin/chromium-browser',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',
];

/** The browser the render service uses, or null when none is installed (set PRINT_BROWSER_PATH to choose one). */
export function findBrowser(): string | null {
  for (const c of CANDIDATES) if (c && existsSync(c)) return c;
  return null;
}

const TIME_LIMIT_MS = 30_000;
let browser: Promise<Browser> | null = null;
let busy = 0;
const waiting: Array<() => void> = [];
const POOL = 2;

async function launch(): Promise<Browser> {
  const path = findBrowser();
  if (!path) throw new RenderError('no_browser', 'No Chrome or Edge found; set PRINT_BROWSER_PATH');
  const b = await puppeteer.launch({
    executablePath: path,
    headless: true,
    args: [
      '--disable-gpu',
      '--font-render-hinting=none',
      '--disable-extensions',
      ...(process.env.CI ? ['--no-sandbox'] : []),
    ],
  });
  b.on('disconnected', () => {
    browser = null;
  });
  return b;
}

async function slot<T>(work: () => Promise<T>): Promise<T> {
  if (busy >= POOL) await new Promise<void>((r) => waiting.push(r));
  busy++;
  try {
    return await work();
  } finally {
    busy--;
    waiting.shift()?.();
  }
}

async function withPage<T>(
  html: string,
  fn: (page: Page) => Promise<T>,
  viewport?: { width: number; height: number },
): Promise<T> {
  return slot(async () => {
    browser ??= launch();
    const b = await browser;
    const page = await b.newPage();
    let timer: NodeJS.Timeout | undefined;
    try {
      await page.setRequestInterception(true);
      page.on('request', (req) => {
        const url = req.url();
        if (url.startsWith('data:') || url === 'about:blank') void req.continue();
        else void req.abort();
      });
      const work = (async () => {
        if (viewport) await page.setViewport({ ...viewport, deviceScaleFactor: 1 });
        await page.emulateMediaType('print');
        await page.setContent(inlineAssets(html), { waitUntil: 'load' });
        await page.evaluate('document.fonts.ready');
        return fn(page);
      })();
      const limit = new Promise<never>((_r, rej) => {
        timer = setTimeout(() => rej(new RenderError('timeout', 'The render took too long')), TIME_LIMIT_MS);
      });
      return await Promise.race([work, limit]);
    } catch (e) {
      if (e instanceof RenderError) throw e;
      throw new RenderError('failed', (e as Error).message);
    } finally {
      if (timer) clearTimeout(timer);
      await page.close().catch(() => undefined);
    }
  });
}

export async function renderPdf(html: string): Promise<Buffer> {
  return withPage(html, async (page) => {
    const pdf = await page.pdf({ preferCSSPageSize: true, printBackground: true });
    return Buffer.from(pdf);
  });
}

/**
 * A page image for the golden checks (§4.12): the print layout at A4 width with the page margin as padding. The
 * margin-box footer (page numbers, copy marking) is a PDF feature and is not in the image.
 */
export async function renderPng(html: string, marginMm = 14, widthPx = 794): Promise<Buffer> {
  const padded = html.replace('</style>', `body{padding:${marginMm}mm}</style>`);
  return withPage(
    padded,
    async (page) => {
      // Resize the viewport to the page and take a plain capture: full-page and clipped captures of a right-to-left
      // page are offset by the scroll origin.
      const height = Number(await page.evaluate('Math.ceil(document.documentElement.scrollHeight)'));
      await page.setViewport({ width: widthPx, height, deviceScaleFactor: 1 });
      return Buffer.from(await page.screenshot({ type: 'png' }));
    },
    { width: widthPx, height: 1123 },
  );
}

export async function closeRenderer(): Promise<void> {
  const b = browser;
  browser = null;
  if (b) await (await b).close().catch(() => undefined);
}
