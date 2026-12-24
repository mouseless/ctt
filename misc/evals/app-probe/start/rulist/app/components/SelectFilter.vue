<template>
  <USelect
    :model-value="model ?? 'All'"
    :items="items"
    :aria-label="label"
    class="w-48"
    @update:model-value="value => model = value === 'All' ? undefined : value"
  />
</template>

<script setup lang="ts">
const { options } = defineProps<{ label: string; options: Option[] }>();
const model = defineModel<string>();

const items = computed(() => [{ label: "All", value: "All" }, ...options]);
</script>
