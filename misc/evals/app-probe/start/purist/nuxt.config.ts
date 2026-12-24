export default defineNuxtConfig({
  modules: ["@nuxt/ui"],
  css: ["~/assets/main.css"],
  ssr: false,
  devtools: { enabled: false },
  ui: { fonts: false },
  icon: { provider: "server", localApiEndpoint: "/_icons", fallbackToApi: false },
  runtimeConfig: { apiBase: "http://localhost:5100" },
  compatibilityDate: "2026-12-01"
});
