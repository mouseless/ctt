<template>
  <UButton
    :to="to"
    :icon="icon"
    :label="label"
  />
</template>

<script setup lang="ts">
defineProps<{ label: string; icon?: string; to: string }>();
</script>
