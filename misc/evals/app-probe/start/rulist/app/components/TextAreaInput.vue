<template>
  <UTextarea
    v-model="model"
    :rows="5"
    class="w-full"
  />
</template>

<script setup lang="ts">
const model = defineModel<string>();
</script>
