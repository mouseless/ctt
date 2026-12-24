import type { InjectionKey } from "vue";

interface PageScope extends Scope {
  /** Whether the data is still on its way, so what stands on it can't show. */
  waiting: boolean;
}

const scopeKey: InjectionKey<PageScope> = Symbol("scope");

/**
 * Gives a component's scope, and passes it on to those inside. Its data is what
 * its `data` loads or names, else the row given, else the data around it.
 */
export function useScope(dataSpec: unknown, row: () => unknown) {
  const outer = inject(scopeKey, createPageScope, true);
  const waiting = computed(() => row() === undefined && outer.waiting);
  const around = reactive({ ...toRefs(outer), data: computed(() => row() ?? outer.data) }) as PageScope;

  const source = computed(() => resolve(dataSpec, around));
  const remote = computed(() => !waiting.value && isRemote(source.value) ? source.value : undefined);
  const { data: loaded, loading } = useRemote(remote, around);

  const scope = reactive({
    ...toRefs(outer),
    data: computed(() => dataSpec === undefined ? around.data : isRemote(source.value) ? loaded.value : source.value),
    waiting: computed(() => waiting.value || (isRemote(source.value) && loaded.value === undefined))
  }) as PageScope;
  provide(scopeKey, scope);

  return { scope, waiting, loading };
}

function createPageScope(): PageScope {
  const route = useRoute();

  return reactive({
    route: computed(() => ({ ...route.query, ...route.params })),
    state: {},
    data: undefined,
    waiting: false
  });
}

function isRemote(value: unknown): value is Spec {
  return (value as Spec | undefined)?.$type === "Remote";
}
