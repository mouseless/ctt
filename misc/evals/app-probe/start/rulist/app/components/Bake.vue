<template>
  <component
    :is="component"
    v-if="!waiting"
    v-bind="bindings"
  />
</template>

<script setup lang="ts">
import type { Component } from "vue";

/**
 * Renders the component a spec's `$type` names, with its props. `data` is the
 * record it stands on, as a table's row is, unless it's the one around it.
 */
const props = defineProps<{ spec: Spec; data?: unknown }>();
const { $type, data: dataSpec, action: actionSpec, model, ...rest } = props.spec;

const component = findComponent($type);
const { scope, waiting, loading } = useScope(dataSpec, () => props.data);
const action = useAction(actionSpec as Spec | Spec[], scope);

const bindings = computed(() => ({
  ...resolve(rest, scope) as object,
  ...(dataSpec !== undefined && { data: scope.data, loading: loading.value }),
  ...(actionSpec !== undefined && { action }),
  ...(typeof model === "string" && {
    "modelValue": scope.state[model],
    "onUpdate:modelValue": (value: unknown) => { scope.state[model] = value; }
  })
}));
</script>

<script lang="ts">
const files = import.meta.glob<{ default: Component }>(["./**/*.vue", "!./Bake.vue"], { eager: true });

function findComponent(type: string) {
  const path = Object.keys(files).find(file => file.endsWith(`/${type}.vue`));
  if(!path) { throw new Error(`No component is named ${type}`); }

  return files[path]!.default;
}
</script>
