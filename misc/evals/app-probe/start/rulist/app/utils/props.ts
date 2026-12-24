/** A table's column or a record's field. */
export interface Field {
  label: string;
  wide?: boolean;
  content: Spec;
}

/** One of an enum's names. */
export interface Option {
  value: string;
  label: string;
  tone?: "neutral" | "info" | "success" | "warning" | "error";
}
