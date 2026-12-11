(() => {
  const { pathname, search, hash } = window.location;
  if (pathname !== "/" || search || hash || window.electronAPI) return;

  try {
    // The Open WebUI client stores its session token before returning from /auth.
    if (window.localStorage.getItem("token")) return;
  } catch {
    // Keep the native entry point if browser storage is unavailable.
    return;
  }

  window.location.replace("/static/sina/index.html");
})();
