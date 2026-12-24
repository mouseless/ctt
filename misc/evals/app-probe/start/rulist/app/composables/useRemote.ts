import type { FetchError } from "ofetch";

/** How many times each event was published. */
export const useEvents = () => useState<Record<string, number>>("events", () => ({}));

/**
 * Loads what a `Remote` names, and again when its path or query changes or one
 * of its `reloadOn` events is published. The last data stays until then.
 */
export function useRemote(spec: Ref<Spec | undefined>, scope: Scope) {
  const events = useEvents();
  const data = shallowRef<unknown>();
  const loading = ref(false);

  const request = computed(() => spec.value && JSON.stringify({
    path: resolvePath(spec.value, scope),
    query: resolve(spec.value.query, scope),
    published: [spec.value.reloadOn ?? []].flat().map(event => events.value[event as string])
  }));

  watch(request, async (now, _, onCleanup) => {
    if(!now) { return; }

    const { path, query } = JSON.parse(now);
    const abort = new AbortController();
    onCleanup(() => abort.abort());

    loading.value = true;
    try {
      data.value = await $fetch<unknown>(path, { baseURL: "/api", query, signal: abort.signal });
    } catch (error) {
      const { statusCode, statusMessage } = error as FetchError;
      if(!abort.signal.aborted) { showError({ statusCode, statusMessage }); }
    } finally {
      if(!abort.signal.aborted) { loading.value = false; }
    }
  }, { immediate: true });

  return { data, loading };
}
