<template>
  <UDashboardPanel>
    <template #header>
      <UDashboardNavbar :title="title">
        <template #leading>
          <UDashboardSidebarCollapse />
          <UButton
            v-if="back"
            :to="back"
            icon="i-lucide-arrow-left"
            label="Back"
            color="neutral"
            variant="ghost"
          />
        </template>
        <template #right>
          <Bake
            v-for="(spec, index) in actions"
            :key="index"
            :spec="spec"
          />
        </template>
      </UDashboardNavbar>
    </template>
    <template #body>
      <Bake
        v-for="(spec, index) in content"
        :key="index"
        :spec="spec"
      />
    </template>
  </UDashboardPanel>
</template>

<script setup lang="ts">
const { title } = defineProps<{
  title?: string;
  back?: string;
  actions?: Spec[];
  content: Spec[];
  data?: object;
  loading?: boolean;
}>();

useHead({ title: () => title });
</script>
