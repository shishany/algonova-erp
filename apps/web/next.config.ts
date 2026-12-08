import type { NextConfig } from 'next';

const config: NextConfig = {
  reactStrictMode: true,
  transpilePackages: ['@algonova/ui', '@algonova/i18n'],
  // Phase 01 ships only the style guide; the back office arrives in phase 02.
  async redirects() {
    return [{ source: '/', destination: '/styleguide', permanent: false }];
  },
};

export default config;
