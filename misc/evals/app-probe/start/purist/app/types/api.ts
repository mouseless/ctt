export const ticketStatuses = ["Open", "InProgress", "Resolved"] as const;
export type TicketStatus = typeof ticketStatuses[number];

export const ticketPriorities = ["Low", "Normal", "High"] as const;
export type TicketPriority = typeof ticketPriorities[number];

export interface Customer {
  id: number;
  name: string;
  company: string;
  email: string;
  phone: string;
  customerSince: string;
}

export interface Ticket {
  id: number;
  subject: string;
  description: string;
  status: TicketStatus;
  priority: TicketPriority;
  customer: { id: number; name: string };
  openedAt: string;
}

export interface OpenTicket {
  customerId: number;
  subject: string;
  description: string;
  priority: TicketPriority;
}
