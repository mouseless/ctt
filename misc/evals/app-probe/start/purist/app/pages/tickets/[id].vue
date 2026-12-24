<template>
  <PagePanel
    :title="ticket.subject"
    back="/tickets"
  >
    <FieldList>
      <FieldItem label="Customer">
        <ULink
          :to="`/customers/${ticket.customer.id}`"
          class="font-medium text-primary"
        >
          {{ ticket.customer.name }}
        </ULink>
      </FieldItem>
      <FieldItem label="Status">
        <TicketStatusBadge :status="ticket.status" />
      </FieldItem>
      <FieldItem label="Priority">
        <TicketPriorityBadge :priority="ticket.priority" />
      </FieldItem>
      <FieldItem label="Opened at">
        {{ formatDateTime(ticket.openedAt) }}
      </FieldItem>
      <FieldItem
        label="Description"
        wide
      >
        <p class="whitespace-pre-line">
          {{ ticket.description }}
        </p>
      </FieldItem>
    </FieldList>
  </PagePanel>
</template>

<script setup lang="ts">
import type { Ticket } from "~/types/api";

const route = useRoute();
const ticket = await useRecord<Ticket>(`/api/tickets/${route.params.id}`);
</script>
