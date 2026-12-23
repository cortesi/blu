import { $, el, icon, download } from './ui.mjs'
import { Bridge } from './bridge.mjs'
import { drawCanvas } from './canvas.mjs'

const fmt = n => n.toLocaleString('en-US')
const scale = n => n < 1024 ? n + ' B' : n < 1024 * 1024 ? (n / 1024).toFixed(1) + ' KiB' : (n / 1048576).toFixed(1) + ' MiB'
const maxOutput = 256 * 1024

export function runtime({ openLine, updateGutter, restart }) {
  const bridge = new Bridge()
  const canvas = $('canvas')
  const shortcut = $('kbd')
  if (!navigator.platform.includes('Mac')) shortcut.textContent = 'Ctrl ↵'
  const lines = new Map()
  const batchSize = 250
  let visible = batchSize
  let epoch = 0, timer = 0, last = 0, time = 0, frame = 0
  let running = false, waiting = false, animated = false, playing = false
  let spent = 0, other = 0, budget = 0, remaining = 0, drawing = []
  let perFrame = true
  let started = false, pauseReason = ''

  function state(text, mode = '') {
    $('#state').textContent = text
    $('#state').className = mode
  }

  function buttons() {
    const replay = animated && started
    const action = running ? 'Stop' : replay ? 'Restart' : 'Run'
    $('#run').replaceChildren(icon(running ? 'stop' : replay ? 'reset' : 'run'), action)
    $('#run').title = running ? 'Stop project' : 'Run from the beginning (Ctrl or ⌘ + Enter)'
    $('#run').classList.toggle('busy', running)
    if (!running) $('#run').append(shortcut)
    const label = playing ? 'Pause' : started ? 'Resume' : 'Play'
    $('#play').replaceChildren(icon(playing ? 'pause' : 'run'), label)
    $('#play').title = label + ' animation'
    $('#play').setAttribute('aria-label', $('#play').title)
    $('#play').hidden = $('#step').hidden = !animated || !remaining
    $('#refill').hidden = !animated || remaining > 0
    $('#reason').textContent = animated && !playing ? pauseReason : ''
  }

  function profile() {
    const items = Array.from(lines.values()).sort((a, b) => b.gas - a.gas)
    updateGutter(items, { peak: items[0]?.gas ?? 0, total: spent })
    const view = $('#gas')
    const extra = other ? ` ${fmt(other)} gas outside the reported lines.` : ''
    const summary = spent
      ? `${fmt(spent)} gas used.${extra}${items.length ? ' Select a line to jump to it.' : ''}`
      : 'Run the project to measure gas by source line.'
    view.replaceChildren(el('p', summary, 'empty'))
    if (view.hidden) return
    for (const line of items.slice(0, visible)) {
      const row = el('button')
      const bar = el('i')
      bar.style.width = (100 * line.gas / items[0].gas) + '%'
      row.append(el('span', `${line.file}:${line.line}`), bar, el('span', fmt(line.gas)))
      row.onclick = () => openLine(line)
      view.append(row)
    }
    if (items.length > visible) {
      const more = el('button', `Show ${fmt(Math.min(batchSize, items.length - visible))} more lines`, 'more')
      more.onclick = () => {
        const scroll = view.scrollTop
        visible += batchSize
        profile()
        view.scrollTop = scroll
        view.children[visible - batchSize + 1]?.focus({ preventScroll: true })
      }
      view.append(more)
    }
  }

  function pause(reason) {
    cancelAnimationFrame(timer)
    playing = false
    pauseReason = reason
    if (animated && remaining) state('Paused', 'quiet')
    buttons()
    profile()
  }

  function stop(message = 'Stopped') {
    ++epoch
    cancelAnimationFrame(timer)
    bridge.stop()
    playing = animated = waiting = running = false
    started = false
    pauseReason = ''
    state(message, 'quiet')
    buttons()
  }

  function clear() {
    stop('Ready')
    lines.clear()
    visible = batchSize
    time = frame = spent = other = 0
    drawing = []
    for (const id of ['stdout', 'result', 'error', 'cost', 'heap', 'time']) $('#' + id).textContent = ''
    $('#stage').hidden = true
    $('#stage').classList.remove('large')
    setZoomIcon()
    profile()
  }

  function report(reply, first) {
    animated = Boolean(reply.animated)
    spent += reply.gas || 0
    other += reply.other_gas || 0
    // Keep the profile cumulative. Only a completed callback earns a fresh
    // budget, so a runaway frame still stops and requires user action.
    if (reply.out_of_gas) remaining = 0
    else if (animated && perFrame) remaining = budget
    else remaining = Math.max(0, remaining - (reply.gas || 0))
    for (const line of reply.lines ?? []) {
      const key = line.file + ':' + line.line
      const prev = lines.get(key)
      if (prev) prev.gas += line.gas
      else lines.set(key, { ...line })
    }
    if (reply.draw?.length || (animated && !drawing.length)) {
      // The playback controls live inside the stage. A callback may wait
      // several frames before drawing anything, so show them immediately.
      drawing = reply.draw ?? []
      $('#stage').hidden = false
      paint()
    }
    const out = $('#stdout')
    if (reply.output && out.textContent.length < maxOutput) {
      const text = out.textContent + reply.output
      out.textContent = text.length > maxOutput ? text.slice(0, maxOutput) + '\n… output truncated' : text
    }
    if (first && reply.result) $('#result').textContent = reply.result
    if (first && !animated && !reply.output && !reply.result && !reply.draw?.length && reply.ok)
      out.textContent = 'Completed without output.'
    $('#error').textContent = reply.error ?? ''
    $('#cost').textContent = fmt(spent) + ' gas'
    $('#cost').title = animated && perFrame && remaining
      ? fmt(budget) + ' gas per frame' : fmt(remaining) + ' gas remaining'
    $('#heap').textContent = reply.memory ? scale(reply.memory) : ''
    $('#time').textContent = animated || frame ? time.toFixed(2) + ' s' : ''
    if (first && animated && remaining && !drawing.length) return
    if (!reply.ok || !animated || !remaining) {
      playing = false
      if (reply.out_of_gas || animated && !remaining) {
        pauseReason = perFrame ? 'Frame exceeded its gas limit.' : 'Whole run used its gas budget.'
        state('Out of gas', 'fault')
      } else if (!reply.ok) state('Failed', 'fault')
      else state('Finished')
      buttons()
    } else if (playing) state('Playing')
    else state('Paused', 'quiet')
    if (first || !playing || frame % 30 === 0) profile()
  }

  async function next(now, step = false) {
    if (waiting || !animated || !remaining || (!playing && !step)) return
    const token = epoch
    waiting = true
    const delta = step || !last ? 1 / 60 : Math.min(0.1, (now - last) / 1000)
    last = now
    time += delta
    ++frame
    const reply = await bridge.send({ op: 'frame', time, delta, gas: remaining })
    if (epoch !== token) return
    waiting = false
    report(reply, false)
    schedule()
  }

  function schedule() {
    if (playing && !waiting && !document.hidden) timer = requestAnimationFrame(next)
  }

  function play() {
    if (!animated || !remaining) return
    playing = started = true
    pauseReason = ''
    last = 0
    state('Playing')
    buttons()
    schedule()
  }

  async function run(project) {
    clear()
    const token = epoch
    running = true
    budget = remaining = project.gas
    perFrame = project.gasScope === 'frame'
    buttons()
    state('Running…')
    const reply = await bridge.send({
      op: 'run', files: project.files, entry: project.entry, gas: budget,
      memory: project.memory * 1048576, optimization: project.optimization,
    })
    if (epoch !== token) return
    report(reply, true)
    // Some scripts only register a callback during initialization. Render
    // its first frame even when continuous playback is disabled.
    if (animated && remaining && !drawing.length) {
      await next(performance.now(), true)
      if (epoch !== token) return
    }
    running = false
    if (animated && remaining && !pauseReason) play()
    else buttons()
  }

  function paint() {
    if (!$('#stage').hidden) drawCanvas(canvas, drawing)
  }

  function setZoomIcon() {
    const expanded = $('#stage').classList.contains('large')
    $('#zoom').replaceChildren(icon(expanded ? 'shrink' : 'zoom'))
    $('#zoom').title = expanded ? 'Restore canvas' : 'Expand canvas'
    $('#zoom').setAttribute('aria-label', $('#zoom').title)
  }
  $('#zoom').onclick = () => {
    $('#stage').classList.toggle('large')
    setZoomIcon()
  }
  $('#saveImage').onclick = () => canvas.toBlob(blob => {
    if (blob) download(blob, 'blu.png')
  })
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape' && $('#stage').classList.contains('large')) $('#zoom').click()
  })
  $('#play').onclick = () => playing ? pause('Paused manually.') : play()
  $('#step').onclick = () => {
    started = true
    pause('Stepped one frame.')
    next(performance.now(), true)
  }
  $('#refill').onclick = () => { remaining = budget; $('#error').textContent = ''; play() }
  $('#reset').onclick = restart
  $('#run').onclick = () => running ? stop() : restart()
  new ResizeObserver(paint).observe(canvas)
  window.addEventListener('resize', paint)
  document.addEventListener('visibilitychange', () => {
    // Suspend the clock without losing the user's play/pause choice.
    cancelAnimationFrame(timer)
    last = 0
    schedule()
  })
  // An inspector can open before the first worker reply. Honor that pause
  // before scheduling the first animation frame.
  return { run, clear, pause, profile, stop, get active() { return running || playing } }
}
