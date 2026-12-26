import { defineConfig } from 'vitest/config';
import react from '@vitejs/plugin-react';

// Prevent Vitest's package check from walking above workspace root in restricted sandboxes.
const proc = (globalThis as { process?: { env?: Record<string, string | undefined> } }).process;
if (proc?.env) {
  proc.env.VITEST_SKIP_INSTALL_CHECKS ??= '1';
}

export default defineConfig({
  plugins: [react()],
  test: {
    environment: 'jsdom',
    globals: true,
    setupFiles: ['./src/test/setup.ts'],
    css: false,
    testTimeout: 15000,
    poolOptions: {
      forks: {
        maxForks: 2,
        minForks: 1,
      },
    },
  },
});
