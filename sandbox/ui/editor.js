import {
  EditorSelection, EditorState, Prec, RangeSet, StateEffect, StateField, countColumn,
} from '@codemirror/state'
import {
  Decoration, EditorView, GutterMarker, ViewPlugin, drawSelection, dropCursor, gutter, highlightActiveLine,
  highlightActiveLineGutter, highlightSpecialChars, hoverTooltip, keymap, lineNumbers,
  rectangularSelection,
} from '@codemirror/view'
import {
  defaultKeymap, history, historyKeymap, indentLess, indentMore, redo, undo,
} from '@codemirror/commands'
import { closeBrackets, closeBracketsKeymap } from '@codemirror/autocomplete'
import { bracketMatching, indentOnInput, indentService, indentUnit } from '@codemirror/language'
import { lintGutter, lintKeymap, setDiagnostics } from '@codemirror/lint'
import { highlightSelectionMatches, openSearchPanel, search, searchKeymap } from '@codemirror/search'

const ink = '#e1e5ee'
const blue = '#74b3ff'
const lilac = '#c2a4ff'
const green = '#84dfbc'
const rose = '#ff8099'
const amber = '#ffb371'
const mono = '"JetBrains Mono", monospace'
const colors = {
  keyword: lilac, name: ink, function: blue, field: '#bbd7fb', builtin: '#80c8ff',
  type: '#74dbdf', string: green, number: amber, literal: '#f7a8d1',
  comment: '#8491aa', attribute: '#d1b3ff', operator: '#c6cde0',
  punctuation: '#a5aec2', key: '#bbd7fb', invalid: rose,
}

const theme = EditorView.theme({
  '&': {
    height: '100%', width: '100%', minWidth: 0, minHeight: 0,
    color: ink, backgroundColor: '#10131b', fontSize: 'var(--blu-editor-size, 14px)',
    '--blu-line-pad': '12px',
  },
  '&.cm-focused': { outline: 'none' },
  '.cm-scroller': {
    fontFamily: mono, lineHeight: '1.65', overflow: 'auto', overscrollBehavior: 'contain',
    fontVariantLigatures: 'none', scrollbarColor: '#3b4357 transparent', scrollbarWidth: 'thin',
  },
  '.cm-content': { padding: '14px 0 24px', caretColor: '#b0cfff' },
  '.cm-line': { padding: '0 var(--blu-line-pad)' },
  '.cm-activeLine': { backgroundColor: '#191e2b' },
  '.cm-gutters': { backgroundColor: '#10131b', color: '#76829a', borderRight: '1px solid #202635' },
  '.cm-lineNumbers .cm-gutterElement': { padding: '0 11px 0 4px', minWidth: '3ch' },
  '.blu-gas': { width: '9px', overflow: 'visible' },
  '.blu-gas .cm-gutterElement': { position: 'relative', width: '9px' },
  '.blu-gas-mark': { position: 'absolute', inset: '1px 0' },
  '.blu-gas-mark::before': {
    content: '""', position: 'absolute', inset: '0 3px', backgroundColor: 'currentColor', borderRadius: '1px',
  },
  '.blu-gas-mark:hover::after': {
    content: 'attr(aria-label)', position: 'absolute', zIndex: 20, left: '14px', top: '-3px',
    border: '1px solid #39435a', borderRadius: '6px', backgroundColor: '#1b2130', color: ink,
    font: '12px/1.5 ' + mono, padding: '4px 8px', whiteSpace: 'nowrap', pointerEvents: 'none',
  },
  '.cm-activeLineGutter': { color: '#c3d1ec', backgroundColor: '#191e2b' },
  '.cm-cursor, .cm-dropCursor': { borderLeftColor: '#bfd7ff', borderLeftWidth: '2px' },
  '&.cm-focused .cm-selectionBackground, .cm-selectionBackground, .cm-content ::selection': {
    backgroundColor: '#34476b',
  },
  '.cm-selectionMatch': { backgroundColor: '#80a8ff22', borderRadius: '2px' },
  '&.cm-focused .cm-matchingBracket': { backgroundColor: '#82afff28', outline: '1px solid #6887b9' },
  '.cm-nonmatchingBracket': { color: rose },
  '.blu-indent': { position: 'relative' },
  '.blu-indent::before': {
    content: '""', position: 'absolute', inset: '0 auto 0 var(--blu-line-pad)',
    width: 'var(--blu-indent)', pointerEvents: 'none',
    backgroundImage: 'repeating-linear-gradient(to right, #93a4c52b 0 1px, transparent 1px 4ch)',
  },
  ...Object.fromEntries(Object.entries(colors).map(([kind, color]) => ['.blu-' + kind, { color }])),
  '.blu-comment': { color: colors.comment, fontStyle: 'italic' },
  '.cm-tooltip': {
    backgroundColor: '#1b2130', color: ink, border: '1px solid #39435a', borderRadius: '7px',
    boxShadow: '0 8px 26px #0005', overflow: 'hidden', fontFamily: mono,
    fontSize: '0.9em', lineHeight: '1.55', maxWidth: 'min(480px, 90vw)',
  },
  '.cm-tooltip-section:not(:first-child)': { borderTop: '1px solid #39435a' },
  '.blu-hover': { padding: '7px 10px', color: '#b2dcff', whiteSpace: 'pre-wrap', overflowWrap: 'anywhere' },
  '.cm-diagnostic': { padding: '6px 10px', margin: 0, borderLeftWidth: '3px', overflowWrap: 'anywhere' },
  '.cm-diagnostic-error': { borderColor: rose },
  '.cm-diagnostic-warning': { borderColor: amber },
  '.cm-lintRange-error, .cm-lintRange-warning': {
    backgroundImage: 'none', textDecorationLine: 'underline', textDecorationStyle: 'wavy',
    textDecorationThickness: '1px', textUnderlineOffset: '3px', textDecorationSkipInk: 'none',
  },
  '.cm-lintRange-error': { textDecorationColor: rose },
  '.cm-lintRange-warning': { textDecorationColor: amber },
  '.cm-lint-marker-error, .cm-lint-marker-warning': {
    display: 'inline-block', content: 'none', width: '7px', height: '7px', borderRadius: '50%',
    verticalAlign: 'middle', marginInline: '5px 3px',
  },
  '.cm-lint-marker-error': { backgroundColor: rose },
  '.cm-lint-marker-warning': { backgroundColor: amber },
  '.cm-panels': { backgroundColor: '#181d29', color: ink, font: '12px/1.55 ' + mono },
  '.cm-panels-top': { borderBottom: '1px solid #31394c' },
  '.cm-panel.cm-search': { padding: '6px 23px 6px 9px' },
  '.cm-panel.cm-search input, .cm-panel.cm-search button, .cm-panel.cm-search label': {
    margin: '2px 5px 2px 0', verticalAlign: 'middle',
  },
  '.cm-panel.cm-search .cm-textfield': {
    boxSizing: 'border-box', width: 'min(22ch, max(8ch, calc(100% - 171px)))',
  },
  '.cm-panel.cm-search input[type=checkbox]': { accentColor: blue, verticalAlign: 'middle' },
  '.cm-panel.cm-search label': { color: '#bac4dc', fontSize: '11px' },
  '.cm-textfield, .cm-button': {
    padding: '3px 4px', background: '#222a3b', border: '1px solid #37425a',
    borderRadius: '4px', font: 'inherit', color: ink, maxWidth: '100%',
  },
  '.cm-button:hover': { background: '#2e3b54', cursor: 'pointer' },
  '.cm-textfield:focus, .cm-button:focus-visible': { outline: '1px solid ' + blue },
  '.cm-panel.cm-search button[name=close]': { color: ink, fontSize: '18px', cursor: 'pointer' },
  '.cm-searchMatch': { backgroundColor: '#ffae5133', outline: '1px solid #ffae5199' },
  '.cm-searchMatch-selected': { backgroundColor: '#e98d3388' },
}, { dark: true })

// Blood addresses UTF-8 bytes. CodeMirror addresses UTF-16 code units, with
// one unit per line break. Build one shared index for each immutable document.
const offsets = new WeakMap()
function positions(state) {
  const { doc, lineBreak } = state
  const known = offsets.get(doc)
  if (known) return known
  const text = doc.toString()
  const bytes = new Uint32Array(text.length + 1)
  let next = 0
  for (let i = 0; i < text.length; i++) {
    const cp = text.codePointAt(i)
    bytes[i] = next
    if (cp > 0xffff) bytes[++i] = next
    next += cp === 10 ? lineBreak.length : cp < 0x80 ? 1 : cp < 0x800 ? 2 : cp < 0x10000 ? 3 : 4
  }
  bytes[text.length] = next

  // Never split a surrogate pair. Out-of-bounds diagnostics can occur when
  // the parser reports a missing token at the end of the file.
  function position(byte, roundUp = false) {
    let low = 0, high = text.length
    while (low < high) {
      const middle = (low + high) >>> 1
      if (bytes[middle] < byte) low = middle + 1
      else high = middle
    }
    if (!roundUp && low && bytes[low] > byte) {
      low--
      if (low && bytes[low] === bytes[low - 1]) low--
    }
    return low
  }
  const index = {
    byte: pos => bytes[pos],
    range(start, end) {
      const from = position(start)
      const to = end > start ? position(end, true) : from
      return { from, to }
    },
  }
  offsets.set(doc, index)
  return index
}

const marks = new Map(Object.keys(colors).map(kind => [kind, Decoration.mark({ class: 'blu-' + kind })]))
const replaceMarks = StateEffect.define()
const syntax = StateField.define({
  create: () => Decoration.none,
  update(current, tr) {
    for (const effect of tr.effects) if (effect.is(replaceMarks)) return effect.value
    return tr.docChanged ? current.map(tr.changes) : current
  },
  provide: field => EditorView.decorations.from(field),
})

function applyAnalysis(view, { spans = [], diagnostics = [] }) {
  const index = positions(view.state)
  const ranges = []
  for (const { start, end, kind } of spans) {
    const mark = marks.get(kind)
    if (!mark) continue
    const { from, to } = index.range(start, end)
    if (from < to) ranges.push(mark.range(from, to))
  }
  const issues = diagnostics.map(({ start, end, severity, message }) => ({
    ...index.range(start, end), message, severity: severity === 'warning' ? 'warning' : 'error',
  }))
  const lint = setDiagnostics(view.state, issues)
  view.dispatch(lint, { effects: replaceMarks.of(Decoration.set(ranges, true)) })
}

// Only paint guides over leading whitespace on visible lines.
function guides(view) {
  const lines = []
  for (const { from, to } of view.visibleRanges) {
    for (let pos = from; pos <= to;) {
      const line = view.state.doc.lineAt(pos)
      const whitespace = line.text.match(/^[ \t]+/)
      if (whitespace && line.from >= from) {
        const width = countColumn(whitespace[0], 4)
        if (width >= 4) {
          const attributes = { style: '--blu-indent:' + width + 'ch' }
          lines.push(Decoration.line({ class: 'blu-indent', attributes }).range(line.from))
        }
      }
      pos = line.to + 1
    }
  }
  return Decoration.set(lines)
}
const indentGuides = ViewPlugin.fromClass(class {
  constructor(view) { this.decorations = guides(view) }
  update(update) {
    if (update.docChanged || update.viewportChanged) this.decorations = guides(update.view)
  }
}, { decorations: plugin => plugin.decorations })

// Match the desktop sandbox. A square-root scale keeps small costs visible
// when one hot loop accounts for almost the entire run.
class GasMark extends GutterMarker {
  constructor(gas, peak, total) {
    super()
    const weight = Math.sqrt(Math.min(1, gas / peak))
    const mix = (cool, hot) => Math.round(cool + (hot - cool) * weight)
    this.color = 'rgb(' + [mix(63, 255), mix(143, 138), mix(168, 76)].join(',') + ')'
    this.label = gas.toLocaleString('en-US') + ' gas · ' + (gas * 100 / total).toFixed(1) + '%'
  }
  eq(other) { return this.color === other.color && this.label === other.label }
  toDOM() {
    const marker = document.createElement('span')
    marker.className = 'blu-gas-mark'
    marker.style.color = this.color
    marker.setAttribute('aria-label', this.label)
    return marker
  }
}

const replaceGas = StateEffect.define()
const gasMarks = StateField.define({
  create: () => RangeSet.empty,
  update(current, tr) {
    if (tr.docChanged) return RangeSet.empty
    for (const effect of tr.effects) if (effect.is(replaceGas)) return effect.value
    return current
  },
})
const gasGutter = gutter({ class: 'blu-gas', markers: view => view.state.field(gasMarks) })

function applyGas(view, entries, scale) {
  const { doc } = view.state
  const costs = new Map()
  let peak = 0, total = 0
  for (const { line, gas } of entries) {
    if (!Number.isInteger(line) || line < 1 || line > doc.lines || !Number.isFinite(gas) || gas <= 0) continue
    const spent = gas + (costs.get(line) ?? 0)
    costs.set(line, spent)
    peak = Math.max(peak, spent)
    total += gas
  }
  const ranges = []
  for (const [line, gas] of costs) {
    const marker = new GasMark(gas, scale.peak || peak, scale.total || total)
    ranges.push(marker.range(doc.line(line).from))
  }
  view.dispatch({ effects: replaceGas.of(RangeSet.of(ranges, true)) })
}

const closesBlock = /^\s*(?:end\b|else(?:if)?\b|until\b|[}\])])/
const opensBlock = /(?:\b(?:then|do|repeat|else)|\bfunction\b[^()]*\([^)]*\)(?:\s*:\s*[^=]+)?|[{[(])$/
function indentation(context, pos) {
  const line = context.lineAt(pos)
  if (line.from === 0) return 0
  const previous = context.lineAt(line.from - 1)
  const code = previous.text.replace(/--.*$/, '').trimEnd()
  const base = context.lineIndent(previous.from, -1)
  const extra = opensBlock.test(code) ? context.unit : 0
  const dedent = closesBlock.test(line.text) ? context.unit : 0
  return Math.max(0, base + extra - dedent)
}

function tab(view) {
  const { state } = view
  if (state.selection.ranges.some(range => !range.empty)) return indentMore(view)
  const edit = state.changeByRange(({ head }) => {
    const line = state.doc.lineAt(head)
    const column = countColumn(line.text, state.tabSize, head - line.from)
    const insert = ' '.repeat(state.tabSize - column % state.tabSize)
    return { changes: { from: head, insert }, range: EditorSelection.cursor(head + insert.length) }
  })
  view.dispatch(edit, { scrollIntoView: true, userEvent: 'input' })
  return true
}

function cursor(state) {
  const { head } = state.selection.main
  const line = state.doc.lineAt(head)
  const index = positions(state)
  return { line: line.number, column: 1 + index.byte(head) - index.byte(line.from) }
}

/**
 * The public offsets are UTF-8 bytes in getText(), with exclusive ends.
 * setText loads a new buffer with fresh history. Give it a file object
 * to retain selection, scroll and undo across switches. Only user edits, including
 * undo and redo, notify onChange. Cursor line and byte column start at one.
 */
export function createEditor(parentElement, { onChange, onCursor, onHover, onRun } = {}) {
  let destroyed = false
  function run() {
    onRun?.()
    return true
  }
  const tooltip = hoverTooltip(async (view, pos, side) => {
    const { state } = view
    const word = state.wordAt(pos)
    if (!word || (pos === word.from && side < 0) || (pos === word.to && side > 0)) return null
    let text
    try {
      text = await onHover(positions(state).byte(word.from))
    } catch {
      // Analysis can be cancelled while the user continues editing.
      return null
    }
    if (!text || destroyed || view.state.doc !== state.doc) return null
    return {
      pos: word.from, end: word.to, above: true,
      create() {
        const dom = document.createElement('div')
        dom.className = 'blu-hover'
        dom.textContent = text
        return { dom }
      },
    }
  }, { hoverTime: 320, hideOnChange: true })

  const extensions = [
    theme, syntax, indentGuides, history(), drawSelection(), dropCursor(), rectangularSelection(),
    highlightSpecialChars(), highlightActiveLine(), highlightActiveLineGutter(),
    gasMarks, gasGutter, lintGutter(), lineNumbers(), highlightSelectionMatches(), search({ top: true }),
    EditorView.contentAttributes.of({
      'aria-label': 'Luau source', spellcheck: 'false', autocapitalize: 'off', autocorrect: 'off',
    }),
    EditorState.allowMultipleSelections.of(true),
    EditorState.tabSize.of(4), indentUnit.of('    '), indentService.of(indentation), indentOnInput(),
    EditorState.languageData.of(() => [{
      commentTokens: { line: '--', block: { open: '--[[', close: ']]' } },
      indentOnInput: closesBlock,
    }]),
    bracketMatching(), closeBrackets(), onHover ? tooltip : [],
    Prec.highest(keymap.of([
      { key: 'Ctrl-Enter', run }, { key: 'Meta-Enter', run },
      { key: 'Tab', run: tab, shift: indentLess },
    ])),
    keymap.of([...closeBracketsKeymap, ...searchKeymap, ...historyKeymap, ...lintKeymap, ...defaultKeymap]),
    EditorView.updateListener.of(update => {
      if (update.docChanged) onChange?.(update.state.sliceDoc())
      if (update.docChanged || update.selectionSet) onCursor?.(cursor(update.state))
    }),
  ]
  function state(doc) {
    // Keep CRLF documents byte-for-byte stable across edits and analysis.
    const crlf = doc.includes('\r\n') && !/[\r\n]/.test(doc.replaceAll('\r\n', ''))
    const separator = crlf ? EditorState.lineSeparator.of('\r\n') : []
    return EditorState.create({ doc, extensions: [extensions, separator] })
  }
  const view = new EditorView({ parent: parentElement, state: state('') })
  const observer = new ResizeObserver(() => view.requestMeasure())
  observer.observe(parentElement)
  // File objects belong to a single project. Removing a module or replacing
  // the project releases its history, including when names are reused.
  const buffers = new WeakMap()
  let current

  return {
    setText(text, file) {
      if (current) buffers.set(current, { state: view.state, scroll: view.scrollSnapshot() })
      current = file
      const saved = file && buffers.get(file)
      if (saved && saved.state.sliceDoc() === text) {
        view.setState(saved.state)
        view.dispatch({ effects: saved.scroll })
      } else {
        view.setState(state(text))
        view.scrollDOM.scrollTop = 0
        view.scrollDOM.scrollLeft = 0
      }
      onCursor?.(cursor(view.state))
    },
    getText: () => view.state.sliceDoc(),
    setAnalysis(analysis) { applyAnalysis(view, analysis) },
    setGas(entries, scale = {}) { applyGas(view, entries, scale) },
    reveal(start, end = start) {
      const { from, to } = positions(view.state).range(start, end)
      view.dispatch({
        selection: { anchor: from, head: to },
        effects: EditorView.scrollIntoView(from, { y: 'center', x: 'nearest' }),
      })
      view.focus()
    },
    focus: () => view.focus(),
    setFontSize(px) {
      if (!Number.isFinite(px) || px <= 0) return
      view.dom.style.setProperty('--blu-editor-size', px + 'px')
      view.requestMeasure()
    },
    undo: () => undo(view),
    redo: () => redo(view),
    find: () => openSearchPanel(view),
    destroy() {
      destroyed = true
      observer.disconnect()
      view.destroy()
    },
  }
}
