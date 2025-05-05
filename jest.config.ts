import { createDefaultEsmPreset, type JestConfigWithTsJest } from 'ts-jest'

const esmPreset = createDefaultEsmPreset({
  diagnostics: true
})

const config: JestConfigWithTsJest = {
  ...esmPreset,
  moduleNameMapper: {
    '^@pryon/rate-limiter/(.*).js$': '<rootDir>/src/$1',
  }
};

console.log(config);
export default config;
