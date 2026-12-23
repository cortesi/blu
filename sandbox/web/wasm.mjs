// No imports are supplied to the module. Files and events enter through JSON.
async function instantiate(source) {
  if (source instanceof WebAssembly.Module) {
    return WebAssembly.instantiate(source);
  }
  if (source instanceof ArrayBuffer || ArrayBuffer.isView(source)) {
    return (await WebAssembly.instantiate(source)).instance;
  }
  const response = await fetch(source);
  if (!response.ok) throw new Error(`Failed to load blu.wasm (HTTP ${response.status})`);
  if (WebAssembly.instantiateStreaming &&
      response.headers.get("Content-Type")?.split(";")[0] === "application/wasm") {
    return (await WebAssembly.instantiateStreaming(response)).instance;
  }
  return (await WebAssembly.instantiate(await response.arrayBuffer())).instance;
}

function buffer(exports, size, use) {
  const ptr = exports.blood_alloc(size, 16) >>> 0;
  if (!ptr) throw new Error("Could not allocate the sandbox message buffer");
  try {
    return use(ptr);
  } finally {
    exports.blood_free(ptr, size);
  }
}

/** Load one independent Sandbox. Send JSON values synchronously and call close() when done. */
export async function loadSandbox(url = new URL("./blu.wasm", import.meta.url)) {
  let wasm = (await instantiate(url)).exports;
  wasm.__wasm_call_ctors?.();
  const handle = wasm.sandbox_open();
  if (!handle) throw new Error("Failed to initialize the sandbox");
  const encoder = new TextEncoder();
  const decoder = new TextDecoder("utf-8", { fatal: true });

  function send(request) {
    const text = JSON.stringify(request);
    if (!wasm) throw new Error("Sandbox is closed");
    if (text === undefined) throw new TypeError("Expected a JSON request");
    const bytes = encoder.encode(text);
    const length = buffer(wasm, bytes.length, ptr => {
      new Uint8Array(wasm.memory.buffer, ptr, bytes.length).set(bytes);
      return wasm.sandbox_request(handle, ptr, bytes.length) >>> 0;
    });
    if (!length) throw new Error("The sandbox returned no response");
    return buffer(wasm, length, ptr => {
      const count = wasm.sandbox_read(handle, ptr, length) >>> 0;
      if (count !== length) throw new Error("Incomplete sandbox response");
      // Blood may have grown memory during either export. Never reuse a view.
      return JSON.parse(decoder.decode(new Uint8Array(wasm.memory.buffer, ptr, count)));
    });
  }

  send.close = () => {
    if (!wasm) return;
    wasm.sandbox_close(handle);
    wasm = null;
  };
  return send;
}
