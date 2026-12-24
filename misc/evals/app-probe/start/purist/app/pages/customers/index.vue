<template>
  <PagePanel title="Customers">
    <UInput
      v-model="search"
      icon="i-lucide-search"
      placeholder="Search"
      aria-label="Search"
      class="w-64"
    />
    <UTable
      :data="customers"
      :columns="columns"
      :loading="pending"
      empty="No customers"
    >
      <template #name-cell="{ row }">
        <ULink
          :to="`/customers/${row.original.id}`"
          class="font-medium text-primary"
        >
          {{ row.original.name }}
        </ULink>
      </template>
      <template #customerSince-cell="{ row }">
        {{ formatDate(row.original.customerSince) }}
      </template>
    </UTable>
  </PagePanel>
</template>

<script setup lang="ts">
import type { TableColumn } from "@nuxt/ui";
import { refDebounced } from "@vueuse/core";
import type { Customer } from "~/types/api";

const columns: TableColumn<Customer>[] = [
  { accessorKey: "name", header: "Name" },
  { accessorKey: "company", header: "Company" },
  { accessorKey: "email", header: "Email" },
  { accessorKey: "phone", header: "Phone" },
  { accessorKey: "customerSince", header: "Customer Since" }
];

const search = ref("");
const debounced = refDebounced(search, 250);

const { data: customers, pending } = useFetch<Customer[]>("/api/customers", {
  query: { search: computed(() => debounced.value || undefined) }
});
</script>
