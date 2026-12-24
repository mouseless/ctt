import { z } from "zod";

export function requiredText(label: string, maxLength: number) {
  return z.string().trim()
    .min(1, `${label} is required`)
    .max(maxLength, `${label} can't be longer than ${maxLength} characters`);
}
