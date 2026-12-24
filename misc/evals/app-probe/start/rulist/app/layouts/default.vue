<template>
  <UDashboardGroup>
    <UDashboardSidebar collapsible>
      <template #header="{ collapsed }">
        <UIcon
          name="i-lucide-headset"
          class="size-5 shrink-0 text-primary"
        />
        <span
          v-if="!collapsed"
          class="font-semibold"
        >Call Center</span>
      </template>
      <template #default="{ collapsed }">
        <UNavigationMenu
          :items="links"
          :collapsed="collapsed"
          orientation="vertical"
        />
      </template>
    </UDashboardSidebar>
    <slot />
  </UDashboardGroup>
</template>

<script setup lang="ts">
import menu from "../../sheets/.ctt/menu.json";

const route = useRoute();
const links = computed(() => menu.map(link => ({ ...link, active: route.path.startsWith(link.to) })));
</script>
