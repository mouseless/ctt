<template>
  <UBadge
    :color="colors[status]"
    :label="formatName(status)"
    variant="subtle"
  />
</template>

<script setup lang="ts">
import type { TicketStatus } from "~/types/api";

defineProps<{ status: TicketStatus }>();

const colors = { Open: "info", InProgress: "warning", Resolved: "success" } as const;
</script>
