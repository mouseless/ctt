<template>
  <nav
    class="
      border-line py-2 text-sm
      max-lg:order-1 max-lg:border-t
      lg:sticky lg:top-0 lg:max-h-screen lg:overflow-y-auto
    "
  >
    <details v-for="group in groups" :key="group.path" :open="group.pages.some(page => page.path === path)">
      <summary class="cursor-pointer py-1 font-bold">{{ group.title }}</summary>
      <NuxtLink
        v-for="page in group.pages"
        :key="page.path"
        :to="page.path"
        class="block py-0.5 pl-4 text-dim wrap-anywhere hover:text-brand"
        exact-active-class="text-brand!"
      >
        {{ page.title }}
      </NuxtLink>
    </details>
  </nav>
</template>
<script setup lang="ts">
const path = usePath();
const groups = await useGroups();
</script>
