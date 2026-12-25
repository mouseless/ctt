export const repository = "https://github.com/mouseless/ctt";

// Read on GitHub only: they're for working on the tool, not with it.
export const unpublished = ["docs/architecture.md", "docs/speed.md"];

// A README is its folder's own page. A dot would make the rest an extension.
export function pagePath(file: string) {
  return `/${file.replace(/(^|\/)README\.md$/, "").replace(/\.md$/, "").replaceAll(".", "-")}`;
}

// Points each link of a file of the repository at its page, or at GitHub where
// the site has none.
export function linkPages(root: string) {
  return (tree: any, { path }: { path: string }) => {
    visit(tree, `file://${path.replace(root, "/")}`);
  };
}

// GitHub's notes: a quote opening with [!IMPORTANT] is titled Important.
export function titleNotes() {
  return (tree: any) => {
    for (const quote of tree.children.filter((node: any) => node.type === "blockquote")) {
      const text = quote.children[0]?.children?.[0];
      const [mark, first, rest] = text?.value?.match(/^\[!([A-Z])([A-Z]+)\]\s*/) ?? [];
      if (!mark) { continue; }

      text.value = text.value.slice(mark.length);
      const title = { type: "text", value: first + rest.toLowerCase() };
      quote.children.unshift({ type: "paragraph", children: [{ type: "strong", children: [title] }] });
    }
  };
}

// A table's row with an empty first cell goes on with the row above it.
export function joinRows() {
  return (tree: any) => {
    for (const table of tree.children.filter((node: any) => node.type === "table")) {
      table.children = table.children.reduce((rows: any[], row: any) => {
        if (row.children[0].children.length) { return [...rows, row]; }

        row.children.forEach((cell: any, i: number) => {
          if (cell.children.length) { rows.at(-1).children[i].children.push({ type: "text", value: " " }, ...cell.children); }
        });

        return rows;
      }, []);
    }
  };
}

function visit(node: any, from: string) {
  if (node.type === "link" || node.type === "definition") { node.url = pageLink(node.url, from); }

  node.children?.forEach((child: any) => visit(child, from));
}

function pageLink(href: string, from: string) {
  if (/^([a-z]+:|#)/.test(href)) { return href; }

  const { pathname, hash } = new URL(href, from);
  const file = pathname.slice(1);
  if (!/^(README|(docs|lang)\/.*)\.md$/.test(file) || unpublished.includes(file)) {
    return `${repository}/blob/main/${file}${hash}`;
  }

  return pagePath(file) + hash;
}
