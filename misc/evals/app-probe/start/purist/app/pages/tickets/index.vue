<template>
  <PagePanel title="Tickets">
    <template #actions>
      <UButton
        to="/tickets/new"
        icon="i-lucide-plus"
        label="Open Ticket"
      />
    </template>
    <USelect
      v-model="status"
      :items="statuses"
      aria-label="Status"
      class="w-48"
    />
    <TicketTable
      :tickets="tickets"
      :loading="pending"
    />
  </PagePanel>
</template>

<script setup lang="ts">
import { ticketStatuses, type Ticket, type TicketStatus } from "~/types/api";

const statuses = [
  { label: "All", value: "All" },
  ...ticketStatuses.map(value => ({ label: formatName(value), value }))
];

const status = ref<TicketStatus | "All">("All");

const { data: tickets, pending } = useFetch<Ticket[]>("/api/tickets", {
  query: { status: computed(() => status.value === "All" ? undefined : status.value) }
});
</script>
