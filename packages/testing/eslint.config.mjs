import base from '@algonova/eslint-config/base';

// Test helpers assert on known shapes; non-null assertions are fine here as they are in test files.
export default [...base, { rules: { '@typescript-eslint/no-non-null-assertion': 'off' } }];
