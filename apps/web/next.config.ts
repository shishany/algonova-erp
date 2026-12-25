import type { NextConfig } from 'next';

const config: NextConfig = {
  reactStrictMode: true,
  transpilePackages: [
    '@algonova/ui',
    '@algonova/i18n',
    '@algonova/kernel',
    '@algonova/identity',
    '@algonova/expression',
    '@algonova/metadata',
    '@algonova/numbering',
    '@algonova/workflow',
    '@algonova/collaboration',
    '@algonova/notify',
    '@algonova/sample-purchasing',
  ],
  // The kernel talks to Postgres from the server; `pg` stays a plain Node dependency.
  serverExternalPackages: ['pg', 'puppeteer-core'],
};

export default config;
