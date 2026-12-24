<template>
  <UInput
    v-model="search"
    icon="i-lucide-search"
    :placeholder="label"
    :aria-label="label"
    class="w-64"
  />
</template>

<script setup lang="ts">
import { watchDebounced } from "@vueuse/core";

defineProps<{ label: string }>();
const model = defineModel<string>();

const search = ref(model.value ?? "");
watchDebounced(search, value => { model.value = value || undefined; }, { debounce: 250 });
</script>
