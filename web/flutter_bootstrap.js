{{flutter_js}}
{{flutter_build_config}}

// Hostinger sends .wasm uncompressed whatever .htaccess says (about 10 MB
// instead of 3.5). scripts/deploy_web.sh uploads a gzip copy next to the
// module and writes its name here; the browser unpacks it while it arrives.
// Only browsers that take the Wasm build ask for the module. If the copy is
// missing or is not gzip, the module itself is loaded as before.
const packedWasm = "";
if (packedWasm && "DecompressionStream" in window) {
  const plainWasm = packedWasm.replace(/\.pack$/, "");
  const originalFetch = window.fetch;

  const unpackedModule = async () => {
    const response = await originalFetch(new URL(packedWasm, document.baseURI));
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const [start, body] = response.body.tee();
    const reader = start.getReader();
    const { value } = await reader.read();
    reader.cancel();
    if (!value || value[0] !== 0x1f || value[1] !== 0x8b) {
      body.cancel();
      throw new Error("not gzip");
    }
    return new Response(body.pipeThrough(new DecompressionStream("gzip")), {
      headers: { "Content-Type": "application/wasm" },
    });
  };

  const fetchUnpacked = async function (input, init) {
    const url = String(input instanceof Request ? input.url : input);
    if (!url.endsWith(plainWasm)) return originalFetch.call(window, input, init);
    // The module is asked for once: put the browser's own fetch back.
    if (window.fetch === fetchUnpacked) window.fetch = originalFetch;
    try {
      return await unpackedModule();
    } catch (error) {
      console.warn("Packed Wasm module not used:", error);
      return originalFetch.call(window, input, init);
    }
  };
  window.fetch = fetchUnpacked;
}

// No service worker: Flutter's is deprecated, and a stale cache would keep
// serving old builds after deploys.
_flutter.loader.load();
