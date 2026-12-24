<template>
  <Bake :spec="content" />
</template>

<script setup lang="ts">
const content = useRoute().meta.content as Spec;
</script>
