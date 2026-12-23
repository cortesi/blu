import { build } from 'esbuild'
import { fileURLToPath } from 'node:url'

await build({
  absWorkingDir: fileURLToPath(new URL('.', import.meta.url)),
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
  legalComments: 'inline',
  logLevel: 'info',
})
