import type { RouterConfig } from "@nuxt/schema";
import menu from "../sheets/.ctt/menu.json";

const pages = import.meta.glob<{ route: string; content: Spec }>(["../sheets/.ctt/pages/**/*.json", "../tries/pages/*.json"], {
  eager: true,
  import: "default"
});

/** A route per page the sheets make or `tries/` has, each rendered by `BakedPage.vue`. */
export default {
  routes: () => [
    { path: "/", redirect: menu[0]!.to },
    ...Object.values(pages).map(({ route, content }) => ({
      path: route.replace(/\{(\w+)\}/g, ":$1"),
      component: () => import("./BakedPage.vue"),
      meta: { content }
    }))
  ]
} satisfies RouterConfig;
