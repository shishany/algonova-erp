import base from '@algonova/eslint-config/base';

// Engine code indexes rows it has just checked; a non-null assertion there states a fact, not a guess.
export default [...base, { rules: { '@typescript-eslint/no-non-null-assertion': 'off' } }];
