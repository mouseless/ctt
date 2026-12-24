<template>
  <h2
    v-if="title"
    class="font-semibold"
  >
    {{ title }}
  </h2>
  <UTable
    :data="data"
    :columns="tableColumns"
    :loading="loading"
    :empty="empty"
  >
    <template
      v-for="column in columns"
      :key="column.label"
      #[`${column.label}-cell`]="{ row }"
    >
      <Bake
        :spec="column.content"
        :data="row.original"
      />
    </template>
  </UTable>
</template>

<script setup lang="ts">
const { columns } = defineProps<{
  title?: string;
  columns: Field[];
  empty: string;
  data?: object[];
  loading?: boolean;
}>();

const tableColumns = computed(() => columns.map(({ label }) => ({ id: label, header: label })));
</script>
