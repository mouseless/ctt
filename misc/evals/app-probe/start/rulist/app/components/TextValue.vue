<template>
  <span class="whitespace-pre-line">{{ value }}</span>
</template>

<script setup lang="ts">
defineProps<{ value?: string | number }>();
</script>
