const date = new Intl.DateTimeFormat("en", { dateStyle: "medium" });
const dateTime = new Intl.DateTimeFormat("en", { dateStyle: "medium", timeStyle: "short" });

export function formatDate(value: string) {
  return date.format(new Date(value));
}

export function formatDateTime(value: string) {
  return dateTime.format(new Date(value));
}

/** "InProgress" reads "In Progress". */
export function formatName(value: string) {
  return value.replace(/(?<=[a-z])(?=[A-Z])/g, " ");
}
