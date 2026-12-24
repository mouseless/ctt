import type { FormError } from "@nuxt/ui";
import type { FetchError } from "ofetch";

interface SendOptions {
  body: object;
  form?: { setErrors: (errors: FormError[]) => void } | null;
}

/**
 * Posts to the API. The fields it refuses show their errors on the form, and
 * anything else that fails shows a toast; either way it gives nothing back.
 */
export function useSend() {
  const toast = useToast();

  async function send<T>(path: string, { body, form }: SendOptions) {
    try {
      return await $fetch<T>(path, { method: "POST", body });
    } catch (error) {
      const errors = (error as FetchError).data?.errors as Record<string, string[]> | undefined;

      if(errors && form) {
        form.setErrors(Object.entries(errors).map(([name, messages]) => ({ name, message: messages[0]! })));
      } else {
        toast.add({ title: "Something went wrong", description: "Please try again.", color: "error" });
      }
    }
  }

  return { send };
}
