// Root ESLint config for root-level config files only. Each workspace package has its own config.
import js from '@eslint/js';
import tseslint from 'typescript-eslint';

export default tseslint.config(
  { ignores: ['**/node_modules/**', '**/.next/**', 'apps/**', 'packages/**', 'docs/**', 'reference/**'] },
  js.configs.recommended,
  ...tseslint.configs.strict,
);
