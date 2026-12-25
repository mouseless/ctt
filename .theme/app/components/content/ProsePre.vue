<template>
  <!-- eslint-disable-next-line vue/no-v-html -->
  <div v-if="drawing" class="drawing overflow-x-auto" v-html="drawing" />
  <div v-else class="relative">
    <pre :class="$props.class"><slot /></pre>
    <button
      :aria-label="copied ? 'Copied' : 'Copy'"
      :title="copied ? 'Copied' : 'Copy'"
      class="
        absolute top-2 right-2 cursor-pointer rounded-md p-2
        bg-(--color-bg-box) text-(--color-fg-box)/60 hover:text-(--color-fg-box)
      "
      @click="copy"
    >
      <svg viewBox="0 0 24 24" class="size-4 fill-none stroke-current stroke-2">
        <path v-if="copied" d="M4 12l6 6L20 6" />
        <path v-else d="M9 9h12v12h-12zM5 15h-2v-12h12v2" />
      </svg>
    </button>
  </div>
</template>
<script setup lang="ts">
const props = defineProps<{ code?: string, language?: string, class?: string }>();

const drawing = ref("");
const copied = ref(false);

async function copy() {
  await navigator.clipboard.writeText(props.code!.trimEnd());
  copied.value = true;
  setTimeout(() => { copied.value = false; }, 2000);
}

onMounted(async () => {
  if (props.language !== "mermaid") { return; }

  const { default: mermaid } = await import("mermaid");
  mermaid.initialize({ startOnLoad: false });
  drawing.value = (await mermaid.render("drawing", props.code!)).svg;
});
</script>
