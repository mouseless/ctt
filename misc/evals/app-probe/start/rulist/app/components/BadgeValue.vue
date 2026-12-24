<template>
  <UBadge
    v-if="option"
    :color="option.tone"
    :label="option.label"
    variant="subtle"
  />
</template>

<script setup lang="ts">
const { value, options } = defineProps<{ value?: string; options: Option[] }>();

const option = computed(() => options.find(item => item.value === value));
</script>
