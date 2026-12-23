import { build } from 'esbuild'
import { appendFileSync, readFileSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

const root = new URL('.', import.meta.url)
const { metafile } = await build({
  absWorkingDir: fileURLToPath(root),
  // Ship the example catalog and playback code together. Keep the large
  // editor separate so it can be cached and tested independently.
  entryPoints: { editor: 'ui/editor.js', playground: 'web/app.mjs' },
  outdir: 'web',
  outExtension: { '.js': '.mjs' },
  external: ['./editor.mjs'],
  bundle: true,
  platform: 'browser',
  format: 'esm',
  target: 'es2022',
  minify: true,
  metafile: true,
  legalComments: 'inline',
  logLevel: 'info',
})

// Many npm packages put the license in a separate file, so esbuild's
// legalComments alone misses it. Include transitive imports and group only
// identical notices, preserving each copyright line.
const read = path => readFileSync(new URL(path, root), 'utf8').trim()
const packages = new Set()
for (const path of Object.keys(metafile.inputs)) {
  const match = path.match(/^(.*node_modules\/(?:@[^/]+\/)?[^/]+)\//)
  if (match) packages.add(match[1])
}
const groups = new Map()
for (const dir of [...packages].sort()) {
  const { name, version, license } = JSON.parse(read(dir + '/package.json'))
  const text = read(dir + '/LICENSE')
  if (license !== 'MIT' || !text.includes('Copyright') || !text.includes('Permission is hereby granted'))
    throw new Error('Review the license for ' + name + '@' + version)
  if (!groups.has(text)) groups.set(text, [])
  groups.get(text).push(name + '@' + version)
}
const notices = [...groups].map(([text, names]) => names.join('\n') + '\n\n' + text).join('\n\n')
if (!notices) throw new Error('No editor dependency licenses found')
appendFileSync(new URL('web/editor.mjs', root), '\n// ' + notices.replaceAll('\n', '\n// ') + '\n')
writeFileSync(new URL('web/licenses.txt', root), [
  'blu playground', read('../LICENSE'),
  'Editor dependencies', notices,
  'JetBrains Mono', read('web/OFL-JetBrainsMono.txt'),
].join('\n\n') + '\n')
