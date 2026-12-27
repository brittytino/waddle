import { defineConfig } from 'vite';

// Relative base so the build works on GitHub Pages (/waddle/) and any other host.
export default defineConfig({
  base: './',
  build: { target: 'es2022', chunkSizeWarningLimit: 800 },
});
