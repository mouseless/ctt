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
const route = useRoute();
const links = computed(() => [
  link("Tickets", "i-lucide-ticket", "/tickets"),
  link("Customers", "i-lucide-users", "/customers")
]);

function link(label: string, icon: string, to: string) {
  return { label, icon, to, active: route.path.startsWith(to) };
}
</script>
