<template>
  <PagePanel
    title="Open Ticket"
    back="/tickets"
  >
    <UForm
      ref="form"
      :schema="schema"
      :state="state"
      :validate-on="[]"
      class="max-w-xl space-y-4"
      @submit="submit"
    >
      <UFormField
        name="customerId"
        label="Customer"
        required
      >
        <USelectMenu
          v-model="state.customerId"
          :items="customers"
          value-key="id"
          label-key="name"
          class="w-full"
        />
      </UFormField>
      <UFormField
        name="subject"
        label="Subject"
        required
      >
        <UInput
          v-model="state.subject"
          class="w-full"
        />
      </UFormField>
      <UFormField
        name="description"
        label="Description"
        required
      >
        <UTextarea
          v-model="state.description"
          :rows="5"
          class="w-full"
        />
      </UFormField>
      <UFormField
        name="priority"
        label="Priority"
        required
      >
        <USelect
          v-model="state.priority"
          :items="[...ticketPriorities]"
          class="w-full"
        />
      </UFormField>
      <UButton
        type="submit"
        label="Open Ticket"
        loading-auto
      />
    </UForm>
  </PagePanel>
</template>

<script setup lang="ts">
import { z } from "zod";
import { ticketPriorities, type Customer, type OpenTicket, type Ticket } from "~/types/api";

const schema = z.object({
  customerId: z.number({ error: "Customer is required" }),
  subject: requiredText("Subject", 80),
  description: requiredText("Description", 1000),
  priority: z.enum(ticketPriorities, { error: "Priority is required" })
});

const form = useTemplateRef("form");
const state = reactive<Partial<OpenTicket>>({
  customerId: undefined,
  subject: "",
  description: "",
  priority: "Normal"
});
const { data: customers } = useFetch<Customer[]>("/api/customers");
const { send } = useSend();

async function submit() {
  const ticket = await send<Ticket>("/api/tickets", { body: state, form: form.value });
  if(!ticket) { return; }

  await navigateTo(`/tickets/${ticket.id}`);
}
</script>
