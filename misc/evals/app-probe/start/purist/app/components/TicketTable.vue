<template>
  <UTable
    :data="tickets"
    :columns="columns"
    :loading="loading"
    empty="No tickets"
  >
    <template #subject-cell="{ row }">
      <ULink
        :to="`/tickets/${row.original.id}`"
        class="font-medium text-primary"
      >
        {{ row.original.subject }}
      </ULink>
    </template>
    <template #customer-cell="{ row }">
      <ULink
        :to="`/customers/${row.original.customer.id}`"
        class="font-medium text-primary"
      >
        {{ row.original.customer.name }}
      </ULink>
    </template>
    <template #status-cell="{ row }">
      <TicketStatusBadge :status="row.original.status" />
    </template>
    <template #priority-cell="{ row }">
      <TicketPriorityBadge :priority="row.original.priority" />
    </template>
    <template #openedAt-cell="{ row }">
      {{ formatDateTime(row.original.openedAt) }}
    </template>
  </UTable>
</template>

<script setup lang="ts">
import type { TableColumn } from "@nuxt/ui";
import type { Ticket } from "~/types/api";

const { hideCustomer } = defineProps<{ tickets?: Ticket[]; loading?: boolean; hideCustomer?: boolean }>();

const allColumns: TableColumn<Ticket>[] = [
  { accessorKey: "subject", header: "Subject" },
  { accessorKey: "customer", header: "Customer" },
  { accessorKey: "status", header: "Status" },
  { accessorKey: "priority", header: "Priority" },
  { accessorKey: "openedAt", header: "Opened at" }
];
const columns = hideCustomer ? allColumns.filter(column => column.header !== "Customer") : allColumns;
</script>
