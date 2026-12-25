<template>
  <main v-if="home" class="mx-auto max-w-232 px-6">
    <Cubes />
    <ContentRenderer :value="page" class="content" />
  </main>
  <main
    v-else
    class="
      mx-auto flex max-w-352 flex-col gap-12 px-6
      lg:grid lg:grid-cols-[14rem_minmax(0,1fr)] lg:items-start
      xl:grid-cols-[14rem_minmax(0,1fr)_14rem]
    "
  >
    <Side />
    <article class="max-w-208 min-w-0">
      <ContentRenderer :value="page" class="content" />
      <Around />
    </article>
    <nav v-if="page.body.toc.links.length" class="sticky top-0 max-h-screen overflow-y-auto py-2 text-sm max-xl:hidden">
      <b>On this page</b>
      <template v-for="link in page.body.toc.links" :key="link.id">
        <a :href="`#${link.id}`" class="block py-0.5 text-dim wrap-anywhere hover:text-brand">{{ link.text }}</a>
        <a
          v-for="child in link.children"
          :key="child.id"
          :href="`#${child.id}`"
          class="block py-0.5 pl-4 text-dim wrap-anywhere hover:text-brand"
        >
          {{ child.text }}
        </a>
      </template>
      <a href="#" class="mt-4 block py-0.5 text-dim hover:text-brand">Back to top</a>
    </nav>
  </main>
</template>
<script setup lang="ts">
const path = usePath();
const home = path === "/";

const { data: page } = await useAsyncData(path, () => queryCollection("content").path(path).first());
if (!page.value) { throw createError({ statusCode: 404, statusMessage: "No such page", fatal: true }); }

useSeoMeta({
  title: home ? "CTT: Cascading Tree Transformer" : `${page.value.title} - CTT`,
  description: page.value.description
});
</script>
