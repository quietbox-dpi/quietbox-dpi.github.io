import { defineConfig } from 'astro/config';

export default defineConfig({
  site: 'https://quietbox-dpi.github.io',
  compressHTML: true, // the default drops the spaces between links on separate lines
  vite: { build: { cssMinify: false } }, // it breaks animation-timeline
});
