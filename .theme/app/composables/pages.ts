export function usePath() {
  return useRoute().path.replace(/(.)\/$/, "$1");
}

// The site's pages in the order they're read, the agents' apart from people's.
export async function useGroups() {
  const agents = usePath().includes("/agents/");
  const { data } = await useAsyncData("groups", async () => {
    const pages = await queryCollection("content").select("path", "title", "body").all();

    return [
      { title: "Language", path: "/lang", index: "Getting started" },
      { title: "Data types", path: "/lang/data-types" },
      { title: "Functions", path: "/lang/functions" },
      { title: "Selectors", path: "/lang/selectors" },
      { title: "Tool", path: "/docs", index: "Overview" },
      { title: "Language", path: "/lang/agents", links: "/docs" },
      { title: "Tool", path: "/docs/agents", links: "/docs" }
    ].map(group => {
      // Pages go in the order the group's own page, or the one named, links them,
      // the rest by title.
      const index = pages.find(page => page.path === (group.links ?? group.path));
      const order = [group.path, ...(index ? links(index.body.value) : [])];
      const place = (page: { path: string }) => (order.indexOf(page.path) + order.length + 1) % (order.length + 1);

      return {
        ...group,
        pages: pages
          .filter(page => page.path === group.path || page.path.replace(/\/[^/]*$/, "") === group.path)
          .sort((a, b) => place(a) - place(b) || a.title.localeCompare(b.title))
          .map(({ path, title }) => ({ path, title: path === group.path ? group.index! : title }))
      };
    });
  });

  return data.value!.filter(group => group.path.endsWith("/agents") === agents);
}

function links(node: any): string[] {
  if (!Array.isArray(node)) { return []; }
  if (node[0] === "a") { return [node[1].href.replace(/#.*/, "")]; }

  return node.flatMap(links);
}
