const encoder = new TextEncoder()
const decoder = new TextDecoder('utf-8', { fatal: true })
const maxSource = 1024 * 1024
const key = 'blu.playground.v1'

export function checkName(name, files) {
  if (!/^[\p{L}\p{N}_. -]+(?:\/[\p{L}\p{N}_. -]+)*\.luau?$/u.test(name)
      || name.split('/').some(part => !part.trim() || part === '.' || part === '..')
      || encoder.encode(name).length > 255) return 'Use a relative .luau or .lua file name.'
  const id = n => n.replace(/\.luau?$/, '')
  if (['canvas', 'json', ''].includes(id(name))) return 'That name is reserved.'
  if (files.some(f => id(f.name) === id(name))) return 'There is already a module with that name.'
  return ''
}

function integer(n, max, fallback) {
  return Number.isSafeInteger(n) && n > 0 && n <= max ? n : fallback
}

export function project(data) {
  const files = []
  let bytes = 0
  if (!Array.isArray(data?.files) || !data.files.length || data.files.length > 128)
    throw new Error('A project needs 1 to 128 source files.')
  for (const { name, source } of data.files) {
    if (typeof name !== 'string' || typeof source !== 'string') throw new Error('Invalid file.')
    const issue = checkName(name, files)
    if (issue) throw new Error(issue)
    bytes += encoder.encode(source).length
    if (bytes > maxSource) throw new Error('Project exceeds 1 MiB of source.')
    files.push({ name, source: source.replace(/\r\n?/g, '\n') })
  }
  const entry = data.entry ?? files[0].name
  if (!files.some(f => f.name === entry)) throw new Error('Entry module not found.')
  return {
    name: typeof data.name === 'string' ? data.name.slice(0, 100) : 'Untitled',
    entry, files, gas: integer(data.gas, 500_000_000, 50_000_000),
    gasScope: data.gasScope === 'run' ? 'run' : 'frame',
    memory: integer(data.memory, 128, 32), optimization: data.optimization === 2 ? 2 : 1,
  }
}

// A shared project travels in the URL fragment. The static server never receives it.
export function linkTo(data) {
  const bytes = encoder.encode(JSON.stringify(project(data)))
  let text = ''
  for (let i = 0; i < bytes.length; i += 4096) text += String.fromCharCode(...bytes.subarray(i, i + 4096))
  const url = new URL(location.href)
  url.hash = 'p=' + btoa(text).replaceAll('+', '-').replaceAll('/', '_').replace(/=+$/, '')
  if (url.href.length > 64000) throw new Error('Link too long. Export the project as JSON in Settings.')
  return url.href
}

export function fromLink(hash) {
  if (!hash.startsWith('#p=')) return null
  if (hash.length > 64000) throw new Error('Project link too long.')
  const bytes = Uint8Array.from(atob(hash.slice(3).replaceAll('-', '+').replaceAll('_', '/')), c => c.charCodeAt(0))
  return project(JSON.parse(decoder.decode(bytes)))
}

// Keep the original single draft under its existing key. Each new draft
// gets its own key so saving one never replaces an unrelated project.
export function loadDrafts() {
  const drafts = new Map()
  let keys
  try { keys = Object.keys(localStorage) } catch { return drafts }
  for (const id of keys) {
    if (id !== key && !id.startsWith(key + '.')) continue
    try {
      const data = JSON.parse(localStorage.getItem(id))
      drafts.set(id, { id, data: project(data), updated: data.updated || 0, stored: true })
    } catch { /* An unreadable draft must not hide the others. */ }
  }
  return drafts
}

export function saveDraft(drafts, draft, data) {
  if (!draft) {
    const id = key + '.' + crypto.getRandomValues(new Uint32Array(4)).join('-')
    draft = { id, data }
    drafts.set(id, draft)
  }
  draft.updated = Date.now()
  try {
    localStorage.setItem(draft.id, JSON.stringify({ ...project(data), updated: draft.updated }))
    draft.stored = true
  } catch {
    // Storage can be disabled or full. Keep the live project in this tab.
    draft.stored = false
  }
  return draft
}
