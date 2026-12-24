<template>
  <UBadge
    :color="colors[priority]"
    :label="priority"
    variant="subtle"
  />
</template>

<script setup lang="ts">
import type { TicketPriority } from "~/types/api";

defineProps<{ priority: TicketPriority }>();

const colors = { Low: "neutral", Normal: "info", High: "error" } as const;
</script>
