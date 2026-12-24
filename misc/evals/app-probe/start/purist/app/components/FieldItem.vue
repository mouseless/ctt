<template>
  <div :class="{ 'sm:col-span-2': wide }">
    <dt class="text-sm text-muted">
      {{ label }}
    </dt>
    <dd class="mt-1">
      <slot />
    </dd>
  </div>
</template>

<script setup lang="ts">
defineProps<{ label: string; wide?: boolean }>();
</script>
