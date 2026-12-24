<template>
  <span v-if="value">{{ time ? formatDateTime(value) : formatDate(value) }}</span>
</template>

<script setup lang="ts">
defineProps<{ value?: string; time?: boolean }>();
</script>
