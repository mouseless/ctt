<template>
  <header class="mx-auto flex max-w-352 flex-wrap items-center gap-x-6 px-6 py-4">
    <NuxtLink to="/" class="flex items-center gap-3 font-mono text-xl font-bold text-strong">
      <img src="/logo.svg" alt="" class="h-7">
      CTT
    </NuxtLink>
    <nav class="ml-auto flex flex-wrap gap-x-6 max-sm:gap-x-4 max-sm:text-sm">
      <NuxtLink v-for="[title, path] in menu" :key="path" :to="path" exact-active-class="text-brand!">{{ title }}</NuxtLink>
    </nav>
  </header>
  <NuxtPage />
  <div class="mt-12 border-t border-line">
    <footer class="mx-auto flex max-w-352 flex-wrap justify-between gap-6 px-6 py-6 font-mono text-sm text-dim">
      <div>
        <NuxtLink to="/" class="flex items-center gap-2 font-bold text-strong opacity-50 grayscale hover:opacity-100">
          <img src="/logo.svg" alt="" class="h-4">
          CTT
        </NuxtLink>
        <p class="mt-4 mb-0">
          Copyright (c) 2026 Mouseless -
          <a :href="`${repository}/blob/main/LICENSE`" class="text-dim hover:text-brand">AGPL-3.0-only</a>
        </p>
      </div>
      <nav class="sm:text-right">
        <NuxtLink
          v-for="[title, path] in menu"
          :key="path"
          :to="path"
          class="block py-0.5 text-dim hover:text-brand"
          exact-active-class="text-brand!"
        >
          {{ title }}
        </NuxtLink>
      </nav>
    </footer>
  </div>
</template>
<script setup lang="ts">
import { repository } from "~~/pages";

const menu = [
  ["Language", "/lang"],
  ["Examples", "/lang/examples"],
  ["Tool", "/docs/tool"],
  ["Agents", "/lang/agents/language"],
  ["GitHub", repository]
];
</script>
