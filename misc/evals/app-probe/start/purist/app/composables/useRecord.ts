import type { MaybeRefOrGetter } from "vue";

/** Loads the one record a page shows; the error page stands in when there's none. */
export async function useRecord<T>(path: MaybeRefOrGetter<string>) {
  const { data, error } = await useFetch<T>(path);

  if(error.value || !data.value) {
    throw createError({
      statusCode: error.value?.statusCode ?? 404,
      statusMessage: error.value?.statusMessage ?? "Not Found",
      fatal: true
    });
  }

  return data as Ref<T>;
}
