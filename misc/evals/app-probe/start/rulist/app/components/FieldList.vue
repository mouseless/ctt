<template>
  <UCard>
    <dl class="grid gap-4 sm:grid-cols-2">
      <div
        v-for="item in items"
        :key="item.label"
        :class="{ 'sm:col-span-2': item.wide }"
      >
        <dt class="text-sm text-muted">
          {{ item.label }}
        </dt>
        <dd class="mt-1">
          <Bake :spec="item.content" />
        </dd>
      </div>
    </dl>
  </UCard>
</template>

<script setup lang="ts">
defineProps<{ items: Field[] }>();
</script>
