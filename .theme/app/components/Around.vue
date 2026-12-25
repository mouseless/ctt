<template>
  <nav class="-mx-3 mt-12 flex flex-wrap justify-between gap-4">
    <NuxtLink v-if="previous" :to="previous.path" :class="button">&larr; {{ previous.title }}</NuxtLink>
    <NuxtLink v-if="next" :to="next.path" :class="button" class="ml-auto">{{ next.title }} &rarr;</NuxtLink>
  </nav>
</template>
<script setup lang="ts">
const path = usePath();
const pages = (await useGroups()).flatMap(group => group.pages);
const place = pages.findIndex(page => page.path === path);
const previous = pages[place - 1];
const next = pages[place + 1];

const button = "rounded-lg px-3 py-1 font-bold text-strong hover:bg-line";
</script>
