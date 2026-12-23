// Run "npm test" in sandbox with Chrome installed, or set CHROME_BIN to a
// local Chromium executable. No browser downloads or external site requests.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { chromium } from 'playwright-core'

const bundle = new URL('../web/editor.mjs', import.meta.url)
const fixture = '<!doctype html><meta charset="UTF-8"><main style="width:640px;height:320px"></main>'

test('the bundle and the standalone notices cover direct and transitive editor dependencies', () => {
  const read = path => readFileSync(new URL(path, bundle), 'utf8').trim()
  const editor = read('editor.mjs').replaceAll('\n// ', '\n')
  const notices = read('licenses.txt')
  const { dependencies } = JSON.parse(read('../package.json'))
  for (const name of [...Object.keys(dependencies), '@lezer/common']) {
    const { version } = JSON.parse(read('../node_modules/' + name + '/package.json'))
    const license = read('../node_modules/' + name + '/LICENSE')
    for (const file of [editor, notices]) {
      assert.ok(file.includes(name + '@' + version), name)
      assert.ok(file.includes(license), name)
    }
  }
  assert.ok(notices.includes(read('../../LICENSE')))
  assert.ok(notices.includes(read('OFL-JetBrainsMono.txt')))
})

test('the browser bundle exposes a working Luau editor', async t => {
  const browser = await chromium.launch(process.env.CHROME_BIN
    ? { executablePath: process.env.CHROME_BIN }
    : { channel: 'chrome' })
  t.after(() => browser.close())
  const page = await browser.newPage()
  const errors = []
  page.on('pageerror', e => errors.push(e.message))
  page.setDefaultTimeout(4000)
  await page.route('**/*', route => {
    const url = new URL(route.request().url())
    if (url.pathname === '/') return route.fulfill({ contentType: 'text/html', body: fixture })
    if (url.pathname === '/editor.mjs') return route.fulfill({ contentType: 'text/javascript', path: fileURLToPath(bundle) })
    return route.abort()
  })
  await page.goto('http://localhost/')
  await page.evaluate(async () => {
    const { createEditor } = await import('/editor.mjs')
    window.log = { changes: [], runs: 0 }
    window.editor = createEditor(document.querySelector('main'), {
      onChange: text => log.changes.push(text),
      onRun: () => log.runs++,
      onCursor: position => { log.cursor = position },
      onHover: async byte => {
        log.hover = byte
        return 'answer: <number>'
      },
    })
    editor.setText('-- Café 🐿️\nlocal answer = 42')
    editor.setAnalysis({
      spans: [{ start: 17, end: 22, kind: 'keyword' }, { start: 23, end: 29, kind: 'name' }],
      diagnostics: [{ start: 32, end: 34, message: 'Unused number', severity: 'warning' }],
    })
  })

  await t.test('byte spans, diagnostics, hover and reveal agree after a multibyte line', async () => {
    assert.deepEqual(await page.evaluate(() => log.changes), [])
    assert.equal(await page.locator('.blu-keyword').innerText(), 'local')
    const name = page.locator('.blu-name')
    assert.equal(await name.innerText(), 'answer')
    assert.equal(await page.locator('.cm-lintRange-warning').innerText(), '42')
    await name.hover()
    const hover = page.locator('.blu-hover')
    assert.equal(await hover.innerText(), 'answer: <number>')
    assert.equal(await page.evaluate(() => log.hover), 23)
    await page.evaluate(() => editor.reveal(23, 29))
    assert.deepEqual(await page.evaluate(() => log.cursor), { line: 2, column: 13 })
    await page.keyboard.insertText('value')
    assert.equal(await page.evaluate(() => editor.getText()), '-- Café 🐿️\nlocal value = 42')
    await page.evaluate(() => editor.undo())
    assert.equal(await page.evaluate(() => log.changes.at(-1)), '-- Café 🐿️\nlocal answer = 42')
    await page.evaluate(() => editor.redo())
    assert.equal(await page.evaluate(() => log.changes.at(-1)), '-- Café 🐿️\nlocal value = 42')
  })

  await t.test('replacing a buffer resets history and edits report byte columns', async () => {
    await page.evaluate(() => {
      editor.setText('🙂')
      editor.reveal(4)
      editor.undo()
    })
    assert.equal(await page.evaluate(() => editor.getText()), '🙂')
    assert.deepEqual(await page.evaluate(() => log.cursor), { line: 1, column: 5 })
    assert.equal(await page.locator('.cm-lintRange-warning').count(), 0)
    await page.keyboard.press('Control+Enter')
    await page.keyboard.press('Meta+Enter')
    assert.equal(await page.evaluate(() => log.runs), 2)
    assert.equal(await page.evaluate(() => editor.getText()), '🙂')
  })

  await t.test('CRLF and supplementary characters keep their original byte positions', async () => {
    await page.evaluate(() => {
      editor.setText('a\r\n🙂\r\nx')
      editor.setAnalysis({ spans: [{ start: 9, end: 10, kind: 'field' }] })
      editor.reveal(9, 10)
    })
    assert.equal(await page.locator('.blu-field').innerText(), 'x')
    assert.deepEqual(await page.evaluate(() => log.cursor), { line: 3, column: 2 })
    await page.keyboard.insertText('y')
    assert.equal(await page.evaluate(() => editor.getText()), 'a\r\n🙂\r\ny')
  })

  await t.test('Luau blocks indent, Tab inserts spaces and Shift+Tab dedents', async () => {
    await page.evaluate(() => { editor.setText('if ok then'); editor.reveal(10) })
    await page.keyboard.press('Enter')
    assert.equal(await page.evaluate(() => editor.getText()), 'if ok then\n    ')
    await page.keyboard.press('Tab')
    assert.equal(await page.evaluate(() => editor.getText()), 'if ok then\n        ')
    await page.keyboard.press('Shift+Tab')
    await page.keyboard.type('end')
    assert.equal(await page.evaluate(() => editor.getText()), 'if ok then\nend')
  })

  await t.test('the gas gutter totals repeated lines and clears stale data on edit', async () => {
    await page.evaluate(() => editor.setGas([
      { line: 2, gas: 700 }, { line: 1, gas: 100 }, { line: 2, gas: 200 }, { line: 3, gas: 5000 },
    ]))
    const marks = page.locator('.blu-gas-mark')
    assert.equal(await marks.count(), 2)
    await marks.first().hover()
    assert.equal(await marks.first().evaluate(mark => getComputedStyle(mark, '::after').content), '"100 gas · 10.0%"')
    assert.equal(await page.locator('.blu-gas').evaluate(el => getComputedStyle(el).overflow), 'visible')
    assert.equal(await marks.nth(1).getAttribute('aria-label'), '900 gas · 90.0%')
    assert.equal(await marks.nth(1).evaluate(el => el.style.color), 'rgb(255, 138, 76)')
    await page.evaluate(() => editor.setGas([{ line: 1, gas: 100 }], { peak: 200, total: 400 }))
    assert.equal(await marks.first().getAttribute('aria-label'), '100 gas · 25.0%')
    await page.keyboard.type(' ')
    assert.equal(await marks.count(), 0)
  })

  await t.test('a resized pane scrolls in both axes and supports find and teardown', async () => {
    await page.evaluate(() => {
      const main = document.querySelector('main')
      main.style.width = '320px'
      main.style.height = '210px'
      editor.setFontSize(16)
      editor.setText('a'.repeat(500) + '\nreturn value'.repeat(125))
      editor.reveal(editor.getText().length)
    })
    await page.waitForFunction(() => document.querySelector('.cm-scroller').scrollTop > 0)
    const scroller = page.locator('.cm-scroller')
    assert.equal(await scroller.evaluate(el => getComputedStyle(el).fontSize), '16px')
    await page.evaluate(() => editor.reveal(499))
    await page.waitForFunction(() => document.querySelector('.cm-scroller').scrollLeft > 0)
    assert.equal(await page.locator('.cm-editor').evaluate(el => el.offsetWidth), 320)
    await page.evaluate(() => editor.find())
    await page.getByRole('textbox', { name: 'Find' }).fill('value')
    await page.keyboard.press('Enter')
    await page.keyboard.press('Escape')
    await page.evaluate(() => editor.destroy())
    assert.equal(await page.locator('.cm-editor').count(), 0)
  })
  assert.deepEqual(errors, [])
})
