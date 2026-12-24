<template>
  <USelect
    v-model="model"
    :items="options"
    class="w-full"
  />
</template>

<script setup lang="ts">
defineProps<{ options: Option[] }>();
const model = defineModel<string>();
</script>
