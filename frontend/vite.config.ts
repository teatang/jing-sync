import { defineConfig } from "vite";
import vue from "@vitejs/plugin-vue";
import path from "path";
import fs from "fs";

const pkg = JSON.parse(fs.readFileSync(path.resolve(__dirname, "./package.json"), "utf-8"));

// https://vite.dev/config/
export default defineConfig({
  plugins: [vue()],
  define: {
    __APP_VERSION__: JSON.stringify(process.env.VITE_APP_VERSION || pkg.version),
  },
  resolve: {
    alias: {
      "@": path.resolve(__dirname, "./src"),
    },
    extensions: [".ts", ".tsx", ".js", ".jsx", ".json", ".vue"],
  },
  build: {
    target: "esnext",
    chunkSizeWarningLimit: 500, // 单位 KB
    cssCodeSplit: true,
    rollupOptions: {
      output: {
        manualChunks(id) {
          if (id.includes("node_modules")) {
            const lib = id.split("node_modules/")[1].split("/")[0];
            return lib.endsWith("-heavy") ? `lib-${lib}` : "vendors";
          }
          try {
            return fs.statSync(id).size > 400 * 1024 ? "large-modules" : null;
          } catch {
            return null;
          }
        },
        entryFileNames: "assets/[name]-[hash].js",
        assetFileNames: "assets/[name]-[hash].[ext]",
      },
    },
  },
  server: {
    port: 8080,
    host: true,
    open: true,
    proxy: {
      "/api": {
        target: "http://localhost:8888",
        changeOrigin: true, // 是否跨域
        // rewrite: (path) => path.replace(/^\/api/, '') // 重写路径，去掉 /api
      },
    },
  },
});
