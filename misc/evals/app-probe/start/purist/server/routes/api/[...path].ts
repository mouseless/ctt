/** Passes every call under /api on to the call center's API. */
export default defineEventHandler(event => {
  const { apiBase } = useRuntimeConfig(event);

  return proxyRequest(event, apiBase + event.path.replace("/api", ""));
});
