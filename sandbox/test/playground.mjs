// Run node --test sandbox/test/playground.mjs after building the editor and
// blu.wasm. Use an installed Chrome or set CHROME_BIN to a Chromium executable.
import assert from 'node:assert/strict'
import { once } from 'node:events'
import { readFile } from 'node:fs/promises'
import { createServer } from 'node:http'
import { extname } from 'node:path'
import test from 'node:test'
import { chromium } from 'playwright-core'
import { examples } from '../web/examples.mjs'

// A non-root deployment also exercises relative workers, Wasm, fonts and icons.
async function serve(t) {
  const types = {
    '.mjs': 'text/javascript', '.wasm': 'application/wasm', '.html': 'text/html',
    '.css': 'text/css', '.ttf': 'font/ttf', '.svg': 'image/svg+xml',
  }
  const assets = new URL('../web/', import.meta.url)
  const server = createServer(async (req, res) => {
    const path = req.url === '/playground/' ? '/playground/index.html' : req.url
    const file = /^\/playground\/([\w.-]+)$/.exec(path)?.[1]
    const type = file && types[extname(file)]
    if (type) {
      try {
        const data = await readFile(new URL(file, assets))
        return res.writeHead(200, { 'Content-Type': type }).end(data)
      } catch (error) {
        return res.writeHead(404).end(error.message)
      }
    }
    res.writeHead(404).end()
  })
  server.listen(0, '127.0.0.1')
  await once(server, 'listening')
  t.after(() => new Promise(resolve => server.close(resolve)))
  return 'http://127.0.0.1:' + server.address().port + '/playground/'
}

async function shows(page, selector, text) {
  const element = page.locator(selector)
  await element.filter({ hasText: text }).waitFor()
  assert.equal(await element.textContent(), text)
}

async function replaceSource(page, text) {
  await page.locator('.cm-content').click()
  await page.keyboard.press('ControlOrMeta+a')
  await page.keyboard.insertText(text)
}

// Headless Chromium keeps every page visible even when another tab opens.
async function setHidden(page, hidden) {
  await page.evaluate(hidden => {
    Object.defineProperty(document, 'hidden', { value: hidden, configurable: true })
    document.dispatchEvent(new Event('visibilitychange'))
  }, hidden)
}

// A visible canvas can still be empty, or contain only the clear color.
// Look for contrasting pixels inside the drawing, excluding letterboxing.
async function hasPicture(page) {
  return page.locator('canvas').evaluate(canvas => {
    const { width, height } = canvas
    const scale = Math.min(width / 480, height / 360)
    const w = Math.floor(480 * scale), h = Math.floor(360 * scale)
    const { data } = canvas.getContext('2d').getImageData(
      Math.round((width - w) / 2) + 2, Math.round((height - h) / 2) + 2, w - 4, h - 4)
    let ink = 0
    for (let i = 0; i < data.length; i += 4) {
      if (Math.abs(data[i] - data[0]) + Math.abs(data[i + 1] - data[1]) +
          Math.abs(data[i + 2] - data[2]) > 40) ink++
    }
    return ink > 100
  })
}

async function chooseProject(page, data) {
  const pending = page.waitForEvent('filechooser')
  await page.click('#import')
  await (await pending).setFiles({
    name: 'project.json', mimeType: 'application/json', buffer: Buffer.from(JSON.stringify(data)),
  })
}

test('the static playground runs in Chromium', async t => {
  const url = await serve(t)
  const browser = await chromium.launch(process.env.CHROME_BIN
    ? { executablePath: process.env.CHROME_BIN }
    : { channel: 'chrome' })
  t.after(() => browser.close())

  async function open(t, href = url, viewport) {
    const page = await browser.newPage({ viewport, serviceWorkers: 'block' })
    const errors = []
    t.after(async () => {
      await page.close()
      assert.deepEqual(errors, [])
    })
    page.setDefaultTimeout(8000)
    page.on('pageerror', error => errors.push(error.message))
    page.on('console', msg => { if (msg.type() === 'error') errors.push(msg.text()) })
    await page.context().route('**/*', route => {
      const target = route.request().url()
      if (target.startsWith(url)) return route.continue()
      errors.push('Unexpected request to ' + target)
      return route.abort()
    })
    await page.addInitScript(() => {
      Object.defineProperty(navigator, 'clipboard', {
        value: { async writeText(text) { window.copied = text } },
      })
    })
    await page.goto(href)
    await page.locator('.cm-content').waitFor()
    return page
  }

  await t.test('Example links open the requested panel under a project URL', async t => {
    const page = await open(t, url + '#gas-profile/gas')
    await page.getByRole('tab', { name: 'Gas', selected: true }).waitFor()
    await page.locator('#gas button').first().waitFor()
    await page.goto(url + '#welcome')
    await page.locator('#stdout', { hasText: 'drew 700 seeds' }).waitFor()
    await page.getByRole('tab', { name: 'Output', selected: true }).waitFor()
    await page.goto(url + '#fireworks/gas')
    await page.locator('#gas button').first().waitFor()
    await page.getByRole('tab', { name: 'Output' }).click()
    await shows(page, '#reason', 'Paused when you opened Gas.')
    await page.getByRole('button', { name: 'Play animation' }).click()
    await shows(page, '#state', 'Playing')
  })

  await t.test('Welcome draws, plays, pauses, steps and exposes host declarations', async t => {
    const page = await open(t)
    await shows(page, '#status', 'No problems')
    await shows(page, '#state', 'Playing')
    assert.match(await page.textContent('#stdout'), /drew 700 seeds/)
    const image = () => page.locator('canvas').evaluate(el => el.toDataURL())
    const initial = await image()
    const start = parseFloat(await page.textContent('#time'))
    await page.waitForFunction(t => parseFloat(document.querySelector('#time').textContent) > t + 0.04, start)
    await page.getByRole('button', { name: 'Pause animation' }).click()
    await shows(page, '#state', 'Paused')
    await shows(page, '#reason', 'Paused manually.')
    assert.ok(await image() !== initial, 'The picture should change when playing')
    const paused = await page.textContent('#time')
    await page.click('#step')
    await page.waitForFunction(old => document.querySelector('#time').textContent !== old, paused)
    await shows(page, '#state', 'Paused')
    await shows(page, '#reason', 'Stepped one frame.')
    await page.getByRole('tab', { name: 'Host API' }).click()
    await page.locator('#api pre', { hasText: 'declare canvas' }).waitFor()
    assert.match(await page.textContent('#api pre'), /declare json/)
  })

  await t.test('Fireworks plays automatically and on Run even when the browser requests reduced motion', async t => {
    const page = await open(t)
    await page.emulateMedia({ reducedMotion: 'reduce' })
    await page.goto(url + '#fireworks')
    await shows(page, '#title', 'Fireworks')
    await shows(page, '#state', 'Playing')
    await page.waitForFunction(() => parseFloat(document.querySelector('#time').textContent) > 0.1)
    assert.equal(await page.textContent('#reason'), '')
    await page.click('#play')
    await shows(page, '#reason', 'Paused manually.')
    const paused = await page.textContent('#time')
    await page.getByRole('button', { name: 'Resume animation' }).click()
    await page.waitForFunction(t => parseFloat(document.querySelector('#time').textContent) > t, parseFloat(paused))
    await page.click('#settings')
    await page.click('#config .dismiss')
    await shows(page, '#reason', 'Paused when you opened Project settings.')
    await page.getByRole('button', { name: /^Restart / }).click()
    await shows(page, '#state', 'Playing')
    await page.getByRole('tab', { name: 'Gas' }).click()
    await page.getByRole('tab', { name: 'Output' }).click()
    await shows(page, '#reason', 'Paused when you opened Gas.')
    await page.click('#settings')
    await page.fill('#budget', '200000')
    await page.click('#config button.primary')
    await page.getByRole('button', { name: /^Run / }).click()
    await shows(page, '#state', 'Playing')
    await page.click('#play')
    await page.keyboard.press('Control+Enter')
    await shows(page, '#state', 'Playing')
  })

  await t.test('Fireworks renews the frame budget and resumes after a hidden tab', async t => {
    const page = await open(t, url + '#fireworks')
    await shows(page, '#state', 'Playing')
    await page.click('#settings')
    assert.equal(await page.inputValue('#gasScope'), 'frame')
    await page.fill('#budget', '100000')
    await page.click('#config button.primary')
    await page.click('#run')
    await page.waitForFunction(() => parseInt(document.querySelector('#cost').textContent.replaceAll(',', '')) > 300000)
    await shows(page, '#state', 'Playing')
    await setHidden(page, true)
    await setHidden(page, false)
    const before = await page.textContent('#time')
    await page.waitForFunction(t => document.querySelector('#time').textContent !== t, before)
    await page.click('#play')
    await setHidden(page, true)
    await setHidden(page, false)
    await shows(page, '#state', 'Paused')
    assert.ok(await hasPicture(page))
  })

  await t.test('a runaway frame stops, and a shared budget still supports Add gas', async t => {
    const page = await open(t, url + '#gas-budget')
    await page.click('#settings')
    assert.equal(await page.inputValue('#gasScope'), 'run')
    await page.fill('#budget', '30000')
    await page.click('#config button.primary')
    await page.click('#run')
    await shows(page, '#state', 'Out of gas')
    await shows(page, '#reason', 'Whole run used its gas budget.')
    const before = await page.textContent('#time')
    await page.click('#refill')
    await page.waitForFunction(t => document.querySelector('#time').textContent !== t, before)
    await page.click('#settings')
    await page.selectOption('#gasScope', 'frame')
    await page.click('#config button.primary')
    await replaceSource(page, 'canvas.animate(function() while true do end end)')
    await page.click('#run')
    await shows(page, '#state', 'Out of gas')
    await shows(page, '#reason', 'Frame exceeded its gas limit.')
    await shows(page, '#time', '0.02 s')
  })

  await t.test('Fireworks starts playing from its link and can pause and step', async t => {
    const page = await open(t, url + '#fireworks')
    await shows(page, '#state', 'Playing')
    await page.getByRole('button', { name: 'Pause animation' }).click()
    await shows(page, '#state', 'Paused')
    assert.ok(await hasPicture(page))
    const before = await page.locator('canvas').evaluate(canvas => canvas.toDataURL())
    await page.click('#step')
    await page.waitForFunction(old => document.querySelector('canvas').toDataURL() !== old, before)
    await shows(page, '#state', 'Paused')
  })

  await t.test('a callback that waits for frame two still gets controls and a clean canvas', async t => {
    const page = await open(t)
    await shows(page, '#state', 'Playing')
    await setHidden(page, true)
    await replaceSource(page, `canvas.animate(function(t, dt)
        if t > dt then canvas.circle(240, 180, 90, "#ffcc00") end
    end)`)
    await page.click('#run')
    await shows(page, '#state', 'Playing')
    await page.click('#play')
    await setHidden(page, false)
    await shows(page, '#state', 'Paused')
    await shows(page, '#time', '0.02 s')
    assert.equal(await hasPicture(page), false)
    assert.equal(await page.textContent('#stdout'), '')
    await page.click('#step')
    await shows(page, '#time', '0.03 s')
    assert.ok(await hasPicture(page))
  })

  await t.test('every drawing example renders from the picker and animations play immediately', async t => {
    const page = await open(t)
    await page.emulateMedia({ reducedMotion: 'reduce' })
    for (const item of examples.filter(e => e.expect === 'Runs' && e.files.some(f => f.source.includes('canvas.')))) {
      await page.click('#examples')
      await page.fill('#filter', item.name)
      await page.locator('#catalog button').filter({ hasText: item.description }).click()
      await shows(page, '#title', item.name)
      const animated = item.files.some(f => f.source.includes('canvas.animate'))
      await shows(page, '#state', animated ? 'Playing' : 'Finished')
      assert.ok(await page.locator('canvas').isVisible(), item.name)
      assert.ok(await hasPicture(page), item.name)
      if (animated) {
        assert.ok(await page.getByRole('button', { name: 'Pause animation' }).isVisible(), item.name)
      }
    }
  })

  await t.test('switching examples saves independent drafts without a replacement prompt', async t => {
    const page = await open(t, url + '#fireworks')
    const dialogs = []
    page.on('dialog', async dialog => { dialogs.push(dialog.message()); await dialog.dismiss() })
    const pick = async (name, drafts = false) => {
      await page.click('#examples')
      if (drafts) await page.click('#browseDrafts')
      await page.fill('#filter', name)
      await page.press('#filter', 'Enter')
      await shows(page, '#title', name)
    }
    await shows(page, '#state', 'Playing')
    await replaceSource(page, 'print("first edit")')
    await pick('Welcome')
    await shows(page, '#state', 'Playing')
    await replaceSource(page, 'print("second edit")')
    await shows(page, '#saved', 'Saved in My drafts')
    await page.click('#run')
    await pick('Fireworks')
    await shows(page, '#state', 'Playing')
    assert.match(await page.textContent('#stdout'), /a new shell rises/)
    await pick('Welcome', true)
    await shows(page, '#stdout', 'Press Run to execute this project.')
    await pick('Fireworks', true)
    await page.goBack()
    await shows(page, '#title', 'Welcome')
    await page.click('#run')
    await shows(page, '#stdout', 'second edit\n')
    await page.goForward()
    await shows(page, '#title', 'Fireworks')
    await page.reload()
    await shows(page, '#stdout', 'Press Run to execute this project.')
    await page.click('#run')
    await shows(page, '#stdout', 'first edit\n')
    await page.goto(url + '#torus')
    await shows(page, '#state', 'Playing')
    await page.click('#settings')
    await page.click('#config button.primary')
    await page.click('#examples')
    await shows(page, '#draftCount', '2')
    assert.deepEqual(dialogs, [])
  })

  await t.test('an existing local project survives imports and selecting a built-in', async t => {
    const page = await open(t)
    await page.evaluate(() => localStorage.setItem('blu.playground.v1', JSON.stringify({
      name: 'Prior work', files: [{ name: 'main.luau', source: 'return 42' }],
    })))
    await page.reload()
    await shows(page, '#title', 'Prior work')
    await page.click('#settings')
    await chooseProject(page, { name: 'Imported', files: [{ name: 'main.luau', source: 'return 99' }] })
    await shows(page, '#title', 'Imported')
    await page.goto(url + '#fireworks')
    await shows(page, '#state', 'Playing')
    await page.click('#examples')
    await page.click('#browseDrafts')
    await shows(page, '#draftCount', '2')
    page.once('dialog', dialog => dialog.accept())
    await page.getByRole('button', { name: 'Delete draft Imported' }).click()
    await shows(page, '#draftCount', '1')
    await page.getByRole('button', { name: /^Prior work/ }).click()
    await shows(page, '#stdout', 'Press Run to execute this project.')
    await page.click('#run')
    await shows(page, '#result', '42')
    await page.reload()
    await shows(page, '#title', 'Prior work')
    await page.click('#examples')
    await shows(page, '#draftCount', '1')
  })

  await t.test('storage failure keeps a draft accessible in the open tab', async t => {
    const page = await open(t)
    await page.evaluate(() => { Storage.prototype.setItem = () => { throw new Error('full') } })
    await replaceSource(page, 'return 123')
    await shows(page, '#saved', 'This tab only')
    await page.goto(url + '#fireworks')
    await shows(page, '#state', 'Playing')
    await page.click('#examples')
    await page.click('#browseDrafts')
    await page.getByRole('button', { name: /^Welcome/ }).click()
    await shows(page, '#saved', 'This tab only')
    await page.click('#run')
    await shows(page, '#result', '123')
  })

  await t.test('the example picker opens all six type errors at their source spans', async t => {
    const page = await open(t)
    await page.click('#examples')
    await page.fill('#filter', 'Type errors')
    await page.click('#catalog button')
    await shows(page, '#status', '6 problems')
    await shows(page, '#count', '6')
    const items = page.locator('#problems button')
    assert.equal(await items.count(), 6)
    const spans = ['orgin', '"3, 4"', '{ x = 10 }', 'distance', 'index + 1', '"red"']
    for (const [index, span] of spans.entries()) {
      const item = items.nth(index)
      const position = await item.locator('strong').textContent()
      const [, line, column] = position.match(/^main\.luau · (\d+):(\d+)$/)
      await item.click()
      await shows(page, '#cursor', 'Ln ' + line + ', Col ' + (Number(column) + span.length))
      assert.equal(await page.evaluate(() => getSelection().toString()), span)
    }
    await page.keyboard.insertText('12')
    await shows(page, '#status', '5 problems')
  })

  await t.test('Gas follows modules, and optimization changes the active bytecode', async t => {
    const page = await open(t, url + '#modules')
    await shows(page, '#state', 'Finished')
    assert.match(await page.textContent('#stdout'), /8 sides: 90.0% of circle/)
    await page.getByRole('tab', { name: 'Gas' }).click()
    const row = page.locator('#gas button', { hasText: 'geometry.luau:' }).first()
    const label = await row.locator('span').first().textContent()
    const costs = await page.locator('#gas button span:last-child').allTextContents()
    const total = costs.reduce((n, cost) => n + Number(cost.replaceAll(',', '')), 0)
    assert.equal(await page.textContent('#cost'), total.toLocaleString('en-US') + ' gas')
    await row.click()
    await shows(page, '#files [aria-current=true]', 'geometry.luau')
    assert.ok((await page.textContent('#cursor')).startsWith('Ln ' + label.split(':')[1] + ','))
    await page.locator('.blu-gas-mark').first().waitFor()
    await page.locator('#files button', { hasText: 'main.luau' }).click()
    await page.getByRole('tab', { name: 'Bytecode' }).click()
    await shows(page, '#compiled', 'main.luau')
    const listing = page.locator('#bytecode pre', { hasText: 'P0 "draw"' })
    const first = await listing.textContent()
    assert.equal(await page.inputValue('#level'), '1')
    await page.selectOption('#level', '2')
    await page.waitForFunction(old => document.querySelector('#bytecode pre').textContent !== old, first)
    assert.match(await listing.textContent(), /Return/)
    await page.selectOption('#level', '1')
    await shows(page, '#bytecode pre', first)
  })

  await t.test('switching modules restores the cursor and independent undo history', async t => {
    const page = await open(t, url + '#modules')
    await shows(page, '#state', 'Finished')
    const source = page.locator('.cm-content')
    const file = name => page.locator('#files button', { hasText: name })
    await replaceSource(page, 'print("résumé")')
    const first = await page.textContent('#cursor')
    await file('geometry.luau').click()
    await replaceSource(page, 'return { sides = 7 }')
    const second = await page.textContent('#cursor')
    await file('main.luau').click()
    await shows(page, '#cursor', first)
    await source.focus()
    await page.keyboard.press('ControlOrMeta+z')
    assert.doesNotMatch(await source.textContent(), /résumé/)
    await file('geometry.luau').click()
    await shows(page, '#cursor', second)
    assert.match(await source.textContent(), /sides = 7/)
    await source.focus()
    await page.keyboard.press('ControlOrMeta+z')
    assert.doesNotMatch(await source.textContent(), /sides = 7/)
  })

  await t.test('long profiles reveal additional rows without dropping costs', async t => {
    const page = await open(t)
    await shows(page, '#state', 'Playing')
    await replaceSource(page, 'local n = 0\n' + 'n += 1\n'.repeat(300) + 'return n')
    await page.click('#run')
    await shows(page, '#state', 'Finished')
    await page.getByRole('tab', { name: 'Gas' }).click()
    await page.locator('#gas .more').click()
    assert.equal(await page.locator('#gas button').count(), 302)
    assert.equal(await page.locator('#gas .more').count(), 0)
  })

  await t.test('create, rename, run and remove an entry module', async t => {
    const page = await open(t, url + '#modules')
    await shows(page, '#state', 'Finished')
    await page.click('#add')
    await page.fill('#name', 'main.lua')
    await page.click('#submit')
    assert.equal(await page.locator('#name').evaluate(input => input.validity.valid), false)
    await page.fill('#name', 'test.luau')
    await page.click('#submit')
    await replaceSource(page, 'print("New entry")')
    await page.click('#manage')
    await page.fill('#name', 'start.luau')
    await page.click('#submit')
    await page.click('#settings')
    await page.selectOption('#entry', 'start.luau')
    await page.click('#config button.primary')
    await page.click('#run')
    await shows(page, '#state', 'Finished')
    await shows(page, '#stdout', 'New entry\n')
    await page.click('#manage')
    page.once('dialog', dialog => dialog.accept())
    await page.click('#remove')
    await shows(page, '#files [aria-current=true]', 'main.luau')
    assert.equal(await page.locator('#files button').count(), 3)
  })

  await t.test('JSON import and a shared link carry Unicode modules without auto-running', async t => {
    const page = await open(t)
    await page.click('#settings')
    await chooseProject(page, { files: [] })
    await page.locator('#toast', { hasText: 'source files' }).waitFor()
    await chooseProject(page, {
      name: 'Unicode', entry: 'main.luau',
      files: [
        { name: 'lib.luau', source: 'return "Olá ☄"' },
        { name: 'main.luau', source: 'print(require("./lib"))' },
      ],
    })
    await shows(page, '#title', 'Unicode')
    await shows(page, '#stdout', 'Press Run to execute this project.')
    await page.click('#share')
    await page.waitForFunction(() => window.copied)
    const link = await page.evaluate(() => window.copied)
    assert.ok(link.startsWith(url + '#p='))
    const shared = await open(t, link)
    await shows(shared, '#title', 'Unicode')
    await shows(shared, '#stdout', 'Press Run to execute this project.')
    await shared.click('#run')
    await shows(shared, '#stdout', 'Olá ☄\n')
  })

  await t.test('the run budget stops a loop, then a fresh run succeeds', async t => {
    const page = await open(t, url + '#runaway-loop')
    await page.click('#settings')
    await page.fill('#budget', '10000')
    await page.click('#config button.primary')
    await page.click('#run')
    await shows(page, '#state', 'Out of gas')
    assert.match(await page.textContent('#error'), /gas limit exceeded/i)
    await replaceSource(page, 'return 42')
    await page.click('#run')
    await shows(page, '#state', 'Finished')
    await shows(page, '#result', '42')
  })

  await t.test('a portrait pane recovers from syntax and runtime failures after editing', async t => {
    const page = await open(t, url, { width: 390, height: 844 })
    await shows(page, '#state', 'Playing')
    const editor = await page.locator('#editor').boundingBox()
    const canvas = await page.locator('canvas').boundingBox()
    assert.ok(editor.height > 100 && canvas.height > 100 && editor.y + editor.height <= canvas.y)
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))
    await replaceSource(page, 'local x = ')
    await shows(page, '#status', '1 problem')
    assert.equal(await page.locator('#stage').isVisible(), false)
    await replaceSource(page, 'error("deliberate failure")')
    await page.keyboard.press('Control+Enter')
    await shows(page, '#state', 'Failed')
    assert.match(await page.textContent('#error'), /deliberate failure/)
    await replaceSource(page, 'print("Recovered")')
    await shows(page, '#status', 'No problems')
    await page.click('#run')
    await shows(page, '#state', 'Finished')
    await shows(page, '#stdout', 'Recovered\n')
    assert.equal(await page.textContent('#error'), '')
    await page.reload()
    await shows(page, '#stdout', 'Press Run to execute this project.')
    await page.click('#run')
    await shows(page, '#stdout', 'Recovered\n')
  })
})
