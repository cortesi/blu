// Keep the compiler responsive while an animation or long-running script is active.
// Termination also drops a trapped instance and its entire WebAssembly heap.
export class Bridge {
  #worker
  #next = 1
  #pending = new Map()

  send(request) {
    if (!this.#worker) {
      const worker = new Worker(new URL('./worker.mjs', import.meta.url), { type: 'module' })
      worker.onmessage = ({ data: { id, reply, fault } }) => {
        if (worker !== this.#worker) return
        if (fault) return this.stop(fault)
        this.#pending.get(id)?.(reply)
        this.#pending.delete(id)
      }
      worker.onerror = e => {
        if (worker === this.#worker) this.stop(e.message || 'Cannot start the WebAssembly worker')
      }
      this.#worker = worker
    }
    const id = this.#next++
    return new Promise(resolve => {
      const timer = setTimeout(() => this.stop('Time limit exceeded'), 15000)
      this.#pending.set(id, reply => {
        clearTimeout(timer)
        resolve(reply)
      })
      this.#worker.postMessage({ id, request })
    })
  }

  stop(error = 'Stopped') {
    this.#worker?.terminate()
    this.#worker = null
    for (const finish of this.#pending.values()) finish({ ok: false, error })
    this.#pending.clear()
  }
}
