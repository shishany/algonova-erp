import nextPlugin from '@next/eslint-plugin-next';
import reactHooks from 'eslint-plugin-react-hooks';
import base from './base.mjs';

/**
 * Screen rules from CLAUDE.md, enforced on every .tsx file:
 *  - rule 8: no raw hex colours (tokens from @algonova/ui only);
 *  - rule 7: no hard-coded text (every label comes from the en/ar catalogues);
 *  - rule 7: logical CSS only (start/end, never left/right).
 */
const RAW_HEX = '#[0-9a-fA-F]{3,8}\\b';
// Tailwind physical-direction utilities: ml-4, pr-2, left-0, right-0, text-left, border-r, rounded-l-lg, scroll-ml…
const PHYSICAL =
  '(^|\\s|:)-?(m[lr]|p[lr]|left|right|border-[lr]|rounded-[lr]|rounded-[tb][lr]|scroll-[mp][lr]|text-(left|right)|float-(left|right)|clear-(left|right))(-|\\s|$)';

export const screenRules = {
  'no-restricted-syntax': [
    'error',
    {
      selector: `Literal[value=/${RAW_HEX}/]`,
      message: 'Use theme tokens (CSS variables / Tailwind token classes), not raw hex colours.',
    },
    {
      selector: `TemplateElement[value.raw=/${RAW_HEX}/]`,
      message: 'Use theme tokens (CSS variables / Tailwind token classes), not raw hex colours.',
    },
    {
      selector: `Literal[value=/${PHYSICAL}/]`,
      message: 'Use logical utilities (ms-/me-/ps-/pe-/start-/end-/text-start/text-end), never left/right.',
    },
    {
      selector: `TemplateElement[value.raw=/${PHYSICAL}/]`,
      message: 'Use logical utilities (ms-/me-/ps-/pe-/start-/end-/text-start/text-end), never left/right.',
    },
    {
      selector: 'JSXText[value=/[A-Za-z\u0600-\u06FF]/]',
      message: 'No hard-coded text: take every label from the en/ar message catalogues.',
    },
    {
      selector:
        'JSXAttribute[name.name=/^(aria-label|title|placeholder|alt|label)$/] > Literal[value=/[A-Za-z\u0600-\u06FF]/]',
      message: 'No hard-coded text: take every label from the en/ar message catalogues.',
    },
  ],
};

/** Next.js apps and React packages. */
export default [
  ...base,
  {
    plugins: { '@next/next': nextPlugin, 'react-hooks': reactHooks },
    rules: {
      ...nextPlugin.configs.recommended.rules,
      ...nextPlugin.configs['core-web-vitals'].rules,
      ...reactHooks.configs.recommended.rules,
      // App Router only: there is no pages/ directory.
      '@next/next/no-html-link-for-pages': 'off',
    },
  },
  { files: ['**/*.tsx'], rules: screenRules },
];
