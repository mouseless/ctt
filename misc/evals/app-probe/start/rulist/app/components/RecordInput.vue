<template>
  <USelectMenu
    v-model="model"
    :items="data"
    :loading="loading"
    value-key="id"
    label-key="name"
    class="w-full"
  />
</template>

<script setup lang="ts">
defineProps<{ data?: { id: number; name: string }[]; loading?: boolean }>();
const model = defineModel<number>();
</script>
