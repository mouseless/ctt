<template>
  <UInput
    v-model="model"
    class="w-full"
  />
</template>

<script setup lang="ts">
const model = defineModel<string>();
</script>
