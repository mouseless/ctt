<template>
  <PagePanel
    :title="customer.name"
    back="/customers"
  >
    <FieldList>
      <FieldItem label="Company">
        {{ customer.company }}
      </FieldItem>
      <FieldItem label="Email">
        {{ customer.email }}
      </FieldItem>
      <FieldItem label="Phone">
        {{ customer.phone }}
      </FieldItem>
      <FieldItem label="Customer Since">
        {{ formatDate(customer.customerSince) }}
      </FieldItem>
    </FieldList>
    <h2 class="font-semibold">
      Tickets
    </h2>
    <TicketTable
      :tickets="tickets"
      :loading="pending"
      hide-customer
    />
  </PagePanel>
</template>

<script setup lang="ts">
import type { Customer, Ticket } from "~/types/api";

const route = useRoute();
const { data: tickets, pending } = useFetch<Ticket[]>(`/api/customers/${route.params.id}/tickets`);
const customer = await useRecord<Customer>(`/api/customers/${route.params.id}`);
</script>
