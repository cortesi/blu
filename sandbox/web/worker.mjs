import { loadSandbox } from './wasm.mjs'

let sandbox
self.onmessage = async ({ data: { id, request } }) => {
  try {
    sandbox ??= loadSandbox()
    const send = await sandbox
    self.postMessage({ id, reply: send(request) })
  } catch (error) {
    self.postMessage({ id, fault: error.message })
  }
}
