<template>
  <UApp>
    <UError
      :error="error"
      redirect="/tickets"
    />
  </UApp>
</template>

<script setup lang="ts">
import type { NuxtError } from "#app";

defineProps<{ error: NuxtError }>();
</script>
