import { fileURLToPath } from "node:url";
import { defineCollection, defineContentConfig } from "@nuxt/content";
import { unpublished } from "./pages";

const cwd = fileURLToPath(new URL("..", import.meta.url));

export default defineContentConfig({
  collections: {
    content: defineCollection({
      type: "page",
      source: ["README.md", "docs/**/*.md", "lang/**/*.md"].map(include => ({ cwd, include, exclude: unpublished }))
    })
  }
});
