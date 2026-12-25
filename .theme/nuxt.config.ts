import { fileURLToPath } from "node:url";
import tailwindcss from "@tailwindcss/vite";
import { joinRows, linkPages, pagePath, titleNotes } from "./pages";

const root = fileURLToPath(new URL("..", import.meta.url));

export default defineNuxtConfig({
  compatibilityDate: "2026-12-01",
  modules: ["@nuxt/content"],
  css: ["~/assets/style.css"],
  vite: { plugins: [tailwindcss()] },
  app: {
    head: {
      htmlAttrs: { lang: "en" },
      // Before any stylesheet, as the first to name a layer places it.
      style: [{ innerHTML: "@layer base, brand, theme, content, utilities;", tagPriority: "critical" }],
      link: [
        { rel: "icon", type: "image/svg+xml", href: "/logo.svg" },
        { rel: "stylesheet", href: "https://brand.mouseless.codes/assets/css/default.css" }
      ]
    }
  },
  content: {
    build: {
      markdown: {
        highlight: { theme: "slack-dark", langs: ["css", "json", "sh", "powershell", "yaml", "crystal"] },
        // The pages are plain markdown: a selector such as :root isn't a component.
        remarkPlugins: {
          "remark-mdc": false,
          "link-pages": { instance: linkPages, options: root },
          "title-notes": { instance: titleNotes },
          "join-rows": { instance: joinRows }
        }
      }
    },
    experimental: { nativeSqlite: true },
    renderer: { anchorLinks: false }
  },
  hooks: {
    "content:file:afterParse"({ file, content }) {
      content.path = pagePath(file.id.split("/").slice(1).join("/"));
    }
  },
  nitro: {
    prerender: { failOnError: true }
  }
});
