<template>
  <UForm
    ref="form"
    :state="state"
    :validate="validate"
    :validate-on="[]"
    class="max-w-xl space-y-4"
    @submit="() => action(state, form)"
  >
    <UFormField
      v-for="input in inputs"
      :key="input.name"
      :name="input.name"
      :label="input.label"
      :required="input.required"
    >
      <Bake
        v-model="state[input.name]"
        :spec="input.content"
      />
    </UFormField>
    <UButton
      type="submit"
      :label="submit"
      loading-auto
    />
  </UForm>
</template>

<script setup lang="ts">
import type { FormError } from "@nuxt/ui";

interface Input {
  name: string;
  label: string;
  required?: boolean;
  maxLength?: number;
  initial?: string;
  content: Spec;
}

const { inputs } = defineProps<{
  inputs: Input[];
  submit: string;
  action: (payload: object, form: unknown) => Promise<boolean>;
}>();

const form = useTemplateRef("form");
const state = reactive<Record<string, string | number | undefined>>(
  Object.fromEntries(inputs.map(({ name, initial }) => [name, initial]))
);

function validate(): FormError[] {
  return inputs.flatMap(({ name, label, required, maxLength = Infinity }) => {
    const text = String(state[name] ?? "").trim();
    if(required && !text) { return { name, message: `${label} is required` }; }
    if(text.length > maxLength) { return { name, message: `${label} can't be longer than ${maxLength} characters` }; }

    return [];
  });
}
</script>
