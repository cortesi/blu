const paths = {
  book: 'M12 6Q7 3 2 5V19Q7 17 12 20Q17 17 22 19V5Q17 3 12 6V20',
  down: 'm7 10 5 5 5-5',
  link: 'M14 9.5a5 5 0 0 1 0 7l-3 3a5 5 0 0 1-7-7l2-2m4 4a5 5 0 0 1 0-7l3-3a5 5 0 0 1 7 7l-2 2',
  settings: 'M4 7h7m4 0h5M4 17h3m4 0h9M15 7a2 2 0 1 0-4 0 2 2 0 1 0 4 0M11 17a2 2 0 1 0-4 0 2 2 0 1 0 4 0',
  run: 'M6 4l13 8-13 8z',
  pause: 'M6 5h3v14H6zm9 0h3v14h-3z',
  stop: 'M5 5h14v14H5z',
  step: 'M5 5l10 7-10 7zm13 0v14',
  reset: 'M4 4v6h6M4 10a8 8 0 1 1 1 7',
  plus: 'M5 12h14M12 5v14',
  close: 'm6 6 12 12M6 18 18 6',
  trash: 'M3 6h18M9 6V3h6v3M5 6l1 15h12l1-15M10 10v7m4-7v7',
  find: 'M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0m-2 5 6 6',
  more: 'M5 12h.01M12 12h.01M19 12h.01',
  file: 'M4 4v16h16V4zm4 4h8v8H8z',
  zoom: 'M4 9V4h5m6 0h5v5m0 6v5h-5m-6 0H4v-5',
  shrink: 'M9 4v5H4m16 0h-5V4m0 16v-5h5M4 15h5v5',
  download: 'M12 3v12m-5-5 5 5 5-5M4 15v5h16v-5',
}

export const $ = selector => document.querySelector(selector)
export function el(tag, text = '', className = '') {
  const element = document.createElement(tag)
  element.textContent = text
  element.className = className
  return element
}

export function icon(name) {
  const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg')
  const fill = ['run', 'pause', 'stop', 'step', 'file'].includes(name)
  const path = document.createElementNS(svg.namespaceURI, 'path')
  svg.setAttribute('viewBox', '0 0 24 24')
  svg.setAttribute('aria-hidden', 'true')
  path.setAttribute('d', paths[name])
  path.setAttribute('stroke', 'currentColor')
  path.setAttribute('stroke-linecap', 'round')
  path.setAttribute('stroke-linejoin', 'round')
  path.setAttribute('stroke-width', name === 'more' ? '3.2' : '1.8')
  path.setAttribute('fill', fill ? 'currentColor' : 'none')
  path.setAttribute('fill-rule', 'evenodd')
  if (name === 'file') path.setAttribute('transform', 'rotate(14 12 12)')
  svg.append(path)
  return svg
}

let timeout
export function toast(text) {
  clearTimeout(timeout)
  $('#toast').textContent = text
  $('#toast').hidden = false
  timeout = setTimeout(() => $('#toast').hidden = true, 4000)
}

export function download(blob, filename) {
  const link = el('a')
  link.href = URL.createObjectURL(blob)
  link.download = filename
  link.click()
  setTimeout(() => URL.revokeObjectURL(link.href), 2000)
}

export function setupUI() {
  for (const target of document.querySelectorAll('[data-icon]')) target.replaceWith(icon(target.dataset.icon))
  for (const button of document.querySelectorAll('.dismiss')) button.onclick = () => button.closest('dialog').close()
  for (const dialog of document.querySelectorAll('dialog')) {
    dialog.onclick = e => {
      if (e.target !== dialog) return
      const { left, top, right, bottom } = dialog.getBoundingClientRect()
      if (e.clientX < left || e.clientX > right || e.clientY < top || e.clientY > bottom) dialog.close()
    }
  }

  const divider = $('#divider')
  const compact = matchMedia('(max-width:760px)')
  function set(value) {
    const percent = Math.round(Math.max(25, Math.min(75, value)))
    divider.setAttribute('aria-valuenow', percent)
    $('main').style.setProperty(compact.matches ? '--top' : '--left', percent + '%')
  }
  function orient() {
    divider.setAttribute('aria-orientation', compact.matches ? 'horizontal' : 'vertical')
    set(compact.matches ? 46 : 50)
  }
  orient()
  compact.onchange = orient
  divider.onpointerdown = e => {
    divider.setPointerCapture(e.pointerId)
    divider.classList.add('dragging')
    e.preventDefault()
  }
  divider.onlostpointercapture = () => divider.classList.remove('dragging')
  divider.onpointermove = e => {
    if (!divider.hasPointerCapture(e.pointerId)) return
    const r = $('main').getBoundingClientRect()
    set(100 * (compact.matches ? (e.clientY - r.top) / r.height : (e.clientX - r.left) / r.width))
  }
  divider.ondblclick = orient
  divider.onkeydown = e => {
    const by = { ArrowRight: 3, ArrowDown: 3, ArrowLeft: -3, ArrowUp: -3 }[e.key]
    if (!by) return
    e.preventDefault()
    set(Number(divider.getAttribute('aria-valuenow')) + by)
  }
}
