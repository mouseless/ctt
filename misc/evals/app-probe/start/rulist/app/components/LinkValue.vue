<template>
  <ULink
    :to="to"
    class="font-medium text-primary"
  >
    {{ value }}
  </ULink>
</template>

<script setup lang="ts">
defineProps<{ value?: string; to: string }>();
</script>
