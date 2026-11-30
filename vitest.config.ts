// Root test-workspace entry point. Unit tests live in each package beside its own
// `vitest.config.ts`; listing those projects here gives one command from the
// repository root —
//
//     pnpm exec vitest run
//
// — alongside the package-scoped `pnpm test` (Turborepo). Only packages that ship
// a `vitest.config.ts` and tests belong in this list; a project with no tests would
// otherwise make the whole run fail. The `projects` field is Vitest 5's replacement
// for the removed standalone `vitest.workspace` file.
import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    projects: [
      'apps/hub',
      'apps/web',
      'packages/ai',
      'packages/auth',
      'packages/core',
      'packages/protocol',
      'packages/sdk',
    ],
  },
});
