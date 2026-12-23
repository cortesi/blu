import { createEditor } from './editor.mjs'
import { examples } from './examples.mjs'
import { Bridge } from './bridge.mjs'
import { project, loadDrafts, saveDraft, checkName, linkTo, fromLink } from './project.mjs'
import { runtime } from './runtime.mjs'
import { $, el, icon, toast, download, setupUI } from './ui.mjs'

setupUI()
const compiler = new Bridge()
const tabs = Array.from(document.querySelectorAll('[role=tab]'))
const drafts = loadDrafts()
let draft, browsingDrafts = false
let current, active, revision = 0, analysisTimer, dirty = false, size = 14
let view = 'output'
const editor = createEditor($('#editor'), {
  onChange(text) {
    active.source = text
    changed()
  },
  onRun: () => run(),
  onCursor({ line, column }) { $('#cursor').textContent = `Ln ${line}, Col ${column}` },
  async onHover(offset) {
    const at = revision
    const reply = await compiler.send({ ...request('hover'), offset })
    return at === revision ? reply.hover ?? '' : ''
  },
})

const engine = runtime({
  restart: () => run(),
  updateGutter(items, scale) { editor.setGas(items.filter(line => line.file === active?.name), scale) },
  openLine({ file, line }) {
    selectFile(file)
    const lines = active.source.split('\n')
    const offset = new TextEncoder().encode(lines.slice(0, line - 1).join('\n')).length + (line > 1 ? 1 : 0)
    editor.reveal(offset, offset + new TextEncoder().encode(lines[line - 1]).length)
  },
})

function request(op) {
  const { files, entry, optimization } = current
  return { op, files, entry, file: active.name, optimization }
}

function draftLocation() {
  history.replaceState({ draft: draft.id }, '', location.pathname + location.search)
}

function draftStatus() {
  return draft.stored ? 'Saved in My drafts' : 'This tab only'
}

function persist(updateLocation = true) {
  const warn = draft?.stored !== false
  draft = saveDraft(drafts, draft, current)
  dirty = false
  if (updateLocation) draftLocation()
  $('#saved').textContent = draftStatus()
  if (!draft.stored && warn) toast('Storage unavailable. Export this draft before closing the tab.')
}

function changed() {
  if (!dirty) engine.clear()
  dirty = true
  ++revision
  $('#saved').textContent = 'Editing…'
  $('#status').textContent = 'Checking…'
  $('#status').className = 'quiet'
  clearTimeout(analysisTimer)
  analysisTimer = setTimeout(() => {
    if (dirty) persist()
    analyze()
  }, 180)
}

function selectFile(name, reload = false) {
  const file = current.files.find(f => f.name === name)
  if (!file || (file === active && !reload)) return
  active = file
  ++revision
  const row = $('#files')
  row.replaceChildren()
  for (const f of current.files) {
    const tab = el('button', f.name)
    if (f.name === current.entry) {
      tab.prepend(icon('file'))
      tab.title = 'Entry module'
    }
    tab.setAttribute('aria-current', String(f === active))
    tab.onclick = () => selectFile(f.name)
    tab.ondblclick = () => fileDialog(true)
    row.append(tab)
  }
  row.querySelector('[aria-current=true]').scrollIntoView({ block: 'nearest', inline: 'nearest' })
  editor.setText(active.source, active)
  engine.profile()
  analyze()
}

function diagnostics({ diagnostics = [], error, spans = [] }) {
  editor.setAnalysis({ spans, diagnostics: diagnostics.filter(item => item.file === active.name) })
  const list = $('#problems')
  list.replaceChildren()
  const count = diagnostics.length + (error ? 1 : 0)
  $('#count').hidden = !count
  $('#count').textContent = String(count)
  $('#status').textContent = count === 0 ? 'No problems' : count === 1 ? '1 problem' : count + ' problems'
  $('#status').className = count ? 'fault' : ''
  if (error || !count) list.append(el('p', error ?? 'No problems found.', 'empty'))
  for (const item of diagnostics) {
    const button = el('button')
    button.append(el('strong', `${item.file} · ${item.line}:${item.column}`), item.message)
    button.onclick = () => {
      selectFile(item.file)
      editor.reveal(item.start, item.end)
    }
    list.append(button)
  }
}

async function analyze() {
  const at = revision
  const reply = await compiler.send(request('analyze'))
  if (at !== revision) return
  diagnostics(reply)
  if (view === 'bytecode') compile()
}

async function compile() {
  const at = revision
  $('#compiled').textContent = active.name
  const result = await compiler.send(request('bytecode'))
  if (at === revision) $('#bytecode pre').textContent = result.bytecode ?? result.error
}

function show(id) {
  if (id !== 'output' && engine.active) {
    const tab = tabs.find(t => t.getAttribute('aria-controls') === id)
    engine.pause('Paused when you opened ' + tab.firstChild.textContent + '.')
  }
  view = id
  for (const tab of tabs) {
    const name = tab.getAttribute('aria-controls')
    const selected = id === name
    $('#' + name).hidden = !selected
    tab.setAttribute('aria-selected', String(selected))
    tab.tabIndex = selected ? 0 : -1
  }
  if (id === 'bytecode') compile()
  if (id === 'gas') engine.profile()
  if (id === 'api') compiler.send({ op: 'api' }).then(r => $('#api pre').textContent = r.api ?? r.error)
}

tabs.forEach((tab, index) => {
  tab.onclick = () => show(tab.getAttribute('aria-controls'))
  tab.onkeydown = e => {
    if (!['ArrowLeft', 'ArrowRight'].includes(e.key)) return
    const next = tabs[(index + tabs.length + (e.key === 'ArrowLeft' ? -1 : 1)) % tabs.length]
    next.click()
    next.focus()
    e.preventDefault()
  }
})
$('#status').onclick = () => show('problems')
$('#level').onchange = () => {
  current.optimization = Number($('#level').value)
  ++revision
  persist()
  analyze()
}

function run() {
  if (dirty) persist()
  show('output')
  engine.run(current)
}

function loadProject(data, saved = null) {
  // Keeping the draft's file objects also keeps its in-tab editor history.
  const next = saved ? saved.data : project(data)
  clearTimeout(analysisTimer)
  draft = saved
  current = next
  dirty = false
  engine.clear()
  $('#title').textContent = current.name
  $('#level').value = String(current.optimization)
  $('#saved').textContent = draft ? draftStatus() : ''
  show('output')
  selectFile(current.entry, true)
  $('#stdout').textContent = 'Press Run to execute this project.'
}

// Only the built-in catalog may start a script without an explicit Run.
function loadExample(example) {
  loadProject(example)
  if (example.expect === 'Runs') run()
  else if (example.expect === 'CheckErrors') show('problems')
}

function catalog() {
  const query = $('#filter').value.trim().toLowerCase()
  const list = $('#catalog')
  list.replaceChildren()
  if (browsingDrafts) return draftCatalog(list, query)
  let group
  for (const item of examples) {
    if (![item.name, item.group, item.description].join(' ').toLowerCase().includes(query)) continue
    if (group !== item.group) list.append(el('h3', group = item.group))
    const button = el('button', item.name)
    button.append(el('small', item.description))
    button.onclick = () => {
      $('#picker').close()
      history.pushState(null, '', '#' + item.slug)
      loadExample(item)
    }
    list.append(button)
  }
  if (!list.childElementCount) list.append(el('p', 'No matching examples.', 'empty'))
}

function recentDrafts() {
  return [...drafts.values()].sort((a, b) => b.updated - a.updated)
}

function draftCatalog(list, query) {
  for (const saved of recentDrafts()) {
    const { name, files, entry } = saved.data
    if (![name, ...files.map(f => f.name)].join(' ').toLowerCase().includes(query)) continue
    const row = el('div', '', 'row')
    const button = el('button', name)
    const date = saved.updated ? new Date(saved.updated).toLocaleString() : 'Saved locally'
    button.append(el('small', [entry, saved.stored ? date : 'This tab only'].join(' · ')))
    button.onclick = () => {
      $('#picker').close()
      history.pushState({ draft: saved.id }, '', location.pathname + location.search)
      loadProject(saved.data, saved)
    }
    const remove = el('button', '', 'deleteDraft')
    remove.title = 'Delete draft ' + name
    remove.setAttribute('aria-label', remove.title)
    remove.append(icon('trash'))
    remove.onclick = () => {
      if (!confirm('Delete the draft “' + name + '”?')) return
      try { localStorage.removeItem(saved.id) } catch {
        if (saved.stored) return toast('Could not delete this draft.')
      }
      drafts.delete(saved.id)
      if (draft === saved) {
        draft = null
        history.replaceState(null, '', location.pathname + location.search)
        $('#saved').textContent = 'Draft deleted'
      }
      browse(true)
    }
    row.append(button, remove)
    list.append(row)
  }
  if (!list.childElementCount) list.append(el('p', query ? 'No matching drafts.' :
    'Edit an example or import a project to save a draft here.', 'empty'))
}

function browse(showDrafts) {
  browsingDrafts = showDrafts
  $('#browseExamples').setAttribute('aria-pressed', String(!showDrafts))
  $('#browseDrafts').setAttribute('aria-pressed', String(showDrafts))
  $('#draftCount').textContent = drafts.size || ''
  const filter = $('#filter')
  filter.placeholder = showDrafts ? 'Filter drafts…' : 'Filter examples…'
  filter.setAttribute('aria-label', showDrafts ? 'Filter drafts' : 'Filter examples')
  filter.value = ''
  catalog()
  $('#catalog').scrollTop = 0
  filter.focus()
}
$('#browseExamples').onclick = () => browse(false)
$('#browseDrafts').onclick = () => browse(true)
$('#examples').onclick = () => {
  if (dirty) persist()
  if (engine.active) engine.pause('Paused when you opened Examples.')
  $('#picker').showModal()
  browse(false)
}
$('#filter').oninput = catalog
$('#filter').onkeydown = e => {
  // Closing the dialog restores focus to its launcher. Don't let the same
  // Enter key activate it again and immediately pause the selected example.
  if (e.key === 'Enter' || e.key === 'ArrowDown') e.preventDefault()
  if (e.key === 'Enter') $('#catalog button')?.click()
  if (e.key === 'ArrowDown') $('#catalog button')?.focus()
}

let renaming = false
function fileDialog(rename) {
  if (!rename && current.files.length >= 128) return toast('A project can have at most 128 files.')
  renaming = rename
  $('#name').setCustomValidity('')
  $('#name').value = rename ? active.name : 'module.luau'
  $('#remove').hidden = !rename || current.files.length < 2
  $('#moduleTitle').textContent = rename ? 'File options' : 'New module'
  $('#submit').textContent = rename ? 'Rename' : 'Create'
  $('#module').showModal()
  $('#name').focus()
  $('#name').setSelectionRange(0, $('#name').value.lastIndexOf('.'))
}
$('#name').oninput = () => $('#name').setCustomValidity('')
$('#module form').onsubmit = e => {
  e.preventDefault()
  const name = $('#name').value.trim()
  const issue = checkName(name, current.files.filter(f => !renaming || f !== active))
  if (issue) {
    $('#name').setCustomValidity(issue)
    return $('#name').reportValidity()
  }
  if (renaming) {
    if (current.entry === active.name) current.entry = name
    active.name = name
  } else current.files.push({ name, source: '--!strict\n\nreturn {}\n' })
  $('#module').close()
  changed()
  selectFile(name, true)
  editor.focus()
}
$('#remove').onclick = () => {
  if (current.files.length <= 1 || !confirm(`Delete ${active.name}?`)) return
  current.files = current.files.filter(f => f !== active)
  if (current.entry === active.name) current.entry = current.files[0].name
  $('#module').close()
  changed()
  selectFile(current.entry)
}
$('#add').onclick = () => fileDialog(false)
$('#manage').onclick = () => fileDialog(true)
$('#find').onclick = () => editor.find()

$('#settings').onclick = () => {
  if (engine.active) engine.pause('Paused when you opened Project settings.')
  $('#entry').replaceChildren(...current.files.map(f => new Option(f.name, f.name)))
  $('#entry').value = current.entry
  $('#budget').value = current.gas
  $('#gasScope').value = current.gasScope
  $('#limit').value = current.memory
  $('#size').value = size
  $('#config').showModal()
}
$('#config form').onsubmit = e => {
  e.preventDefault()
  size = Number($('#size').value)
  editor.setFontSize(size)
  const settings = {
    entry: $('#entry').value, gas: Number($('#budget').value),
    gasScope: $('#gasScope').value, memory: Number($('#limit').value),
  }
  $('#config').close()
  if (Object.keys(settings).every(key => current[key] === settings[key])) return
  Object.assign(current, settings)
  changed()
  selectFile(active.name, true)
}
$('#export').onclick = () => {
  download(new Blob([JSON.stringify(current, null, 2)], { type: 'application/json' }), 'blu-project.json')
}
$('#import').onclick = () => $('#upload').click()
$('#upload').onchange = async () => {
  const file = $('#upload').files[0]
  if (!file) return
  $('#upload').value = ''
  try {
    if (file.size > 8 * 1048576) throw new Error('File exceeds 8 MiB.')
    const text = await file.text()
    const incoming = project(/\.luau?$/.test(file.name)
      ? { name: file.name, files: [{ name: file.name, source: text }] } : JSON.parse(text))
    if (dirty) persist()
    $('#config').close()
    loadProject(incoming)
    persist()
  } catch (error) { toast(error.message) }
}
$('#share').onclick = async () => {
  let link
  try {
    link = linkTo(current)
    await navigator.clipboard.writeText(link)
    toast('Project link copied')
  } catch (error) {
    if (link) prompt('Copy this project link', link)
    else toast(error.message)
  }
}

function start() {
  try {
    const incoming = fromLink(location.hash)
    if (incoming) return loadProject(incoming)
    const [slug, panel] = location.hash.slice(1).split('/')
    const example = examples.find(e => e.slug === slug)
    if (example) {
      const tab = tabs.find(t => t.getAttribute('aria-controls') === panel)
      loadExample(example)
      if (tab) show(panel)
      return
    }
    const saved = drafts.get(history.state?.draft) ?? recentDrafts()[0]
    if (saved) {
      loadProject(saved.data, saved)
      draftLocation()
      return
    }
  } catch (error) { toast('Cannot load project. ' + error.message) }
  loadExample(examples[0])
}
// Drafts share a URL, so Back and Forward can change history state alone.
window.addEventListener('popstate', () => {
  if (dirty) persist(false)
  start()
})
window.addEventListener('pagehide', () => { if (dirty) persist() })
document.addEventListener('keydown', e => {
  if (e.key === 'Enter' && (e.ctrlKey || e.metaKey) && !e.defaultPrevented && !$('dialog[open]')) {
    e.preventDefault()
    run()
  }
})
start()
