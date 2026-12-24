import type { FormError } from "@nuxt/ui";
import { FetchError } from "ofetch";

interface Form {
  setErrors: (errors: FormError[]) => void;
}

/**
 * Gives the function that runs a component's action, or its list of actions in
 * order, and says whether all went well. The fields the API refuses show their
 * errors on the form given, and anything else that fails shows a toast.
 */
export function useAction(spec: Spec | Spec[], scope: Scope) {
  const events = useEvents();
  const router = useRouter();
  const toast = useToast();

  const runners: Record<string, (action: Spec, scope: Scope) => unknown> = {
    Request: (action, scope) => $fetch<unknown>(resolvePath(action, scope), {
      baseURL: "/api",
      method: action.method as "POST",
      query: resolve(action.query, scope) as object,
      body: (action.body === undefined ? scope.payload : resolve(action.body, scope)) as object
    }),
    Redirect: (action, scope) => router.push(resolvePath(action, scope)),
    Publish: action => {
      const event = action.event as string;
      events.value[event] = (events.value[event] ?? 0) + 1;
    }
  };

  return async function run(payload?: unknown, form?: Form | null) {
    const running: Scope = { ...scope, payload };

    try {
      for(const action of [spec].flat()) {
        const runner = runners[action.$type];
        if(!runner) { throw new Error(`No action is named ${action.$type}`); }

        const result = await runner(action, running);
        if(action.$type === "Request") { running.response = result; }
      }

      return true;
    } catch (error) {
      if(!(error instanceof FetchError)) { throw error; }

      const errors = error.data?.errors as Record<string, string[]> | undefined;
      if(errors && form) {
        form.setErrors(Object.entries(errors).map(([name, messages]) => ({ name, message: messages[0]! })));
      } else {
        toast.add({ title: "Something went wrong", description: "Please try again.", color: "error" });
      }

      return false;
    }
  };
}
