import { defineConfig } from 'vite';
import { resolve } from 'path';

export default defineConfig({
  base: './',
  build: {
    rollupOptions: {
      input: {
        main: resolve(__dirname, 'index.html'),
        droneOperations: resolve(__dirname, 'drone-operations.html'),
        v2: resolve(__dirname, 'v2/index.html')
      }
    }
  }
});
