# blu playground

Edit and run Luau in a browser. The [Ruau Sandbox](https://github.com/cortesi/ruau-sandbox)
port uses blu for checking, compiling and execution. It runs entirely on the
client. The static server only delivers the page and its assets.

## Run it

Use the [workspace's Blood toolchain](../workspace.blood), Python 3.10+, a recent Node.js with npm, and `wasm-ld`.
The [linker lookup](wasm/README.md) also finds the copy bundled with Rust.
From the repository root, run

```sh
./sandbox/play.sh
```

Open [127.0.0.1:8731](http://127.0.0.1:8731/). Set `PORT` for another port.
The first build installs the locked editor dependencies. To serve the page
elsewhere, run `./sandbox/play.sh build --release` and serve just the contents of
`sandbox/web/` over HTTP with JavaScript modules and WebAssembly enabled.
Keep the license files with the assets. The build includes the CodeMirror and
other editor notices in `editor.mjs` and collects the playground, editor and font
licenses in [licenses.txt](https://cortesi.github.io/blu/licenses.txt). The compiled
module, browser bundles and collected licenses are build products ignored by Git.

## Try the examples

Built-in animations start playing when you open them, including Welcome
on a fresh visit. **Run** and **Restart**
start the script from the beginning and play the animation. Use **Pause**
and **Resume** under the canvas to keep your place. A link ending in `#welcome`
opens the sunflower example even if the browser has a saved draft. Append
a panel name to open it directly, as in `#gas-profile/gas`.

- **Welcome** draws a sunflower. Edit the seed count, then press Run or
  Ctrl-Enter (⌘-Enter on Mac). Pause and single-step with the canvas controls.
- **Type errors** gives the checker six mistakes to find. Click an issue to
  select its source. Hover a name for its type. You can still run code with
  type errors.
- **Modules** shows `require` across three files. Add a module with `+`.
  Rename or delete the current file with `…`. Update its imports by hand.
  Change the entry module under Project settings. Each file keeps its
  cursor, scroll position and undo history while the project is open.
- **Gas profile** counts every VM instruction on its source line across
  modules. Library instructions and work such as copying strings count
  toward the last project line executed. Each run or animation frame
  reports up to 16,384 lines with costs. The total includes any remaining
  work, which the profile shows separately. The memory reading
  shows bytes currently charged to the VM. **Gas budget** deliberately shares
  a small allowance across frames. Use **Add gas** to continue it.
- **Bytecode** shows the active file at O1 or O2. **Host API** lists the
  declarations for `canvas` and `json`.

The [22 examples](examples/) include two deliberate runtime failures.
By default, the script and each animation frame get 50 million VM steps
apiece. An animation can keep playing as long as each frame finishes within
its limit. The gas counter shows total work since Run. Select **Whole run**
under **Project settings → Animation budget** to share one allowance across
all frames. Switching away from the browser tab suspends playback until you return.

The VM shares 32 MiB across frames by default. Settings allow up to 500 million steps and
128 MiB. The browser also stops a worker after a 15-second request timeout.
These limits apply to the VM and worker requests. Browser memory for the
editor, compiler and canvas is separate.

Switch examples freely. Edits and imports save to **My drafts** in the
example picker. Each example opens with its original source, and each
draft keeps its own files and settings. If browser storage is unavailable,
drafts stay in the current tab until you reload or close it. Use **Export JSON**
in Project settings to keep a separate copy. Import accepts a JSON project
or a Luau file.
Share copies a URL containing the source in its fragment. Anyone with the
link can read it. Shared, imported and restored projects wait for Run.

## Build and test

```sh
./check.sh sandbox/
./sandbox/play.sh test
```

The first command runs the native Blood tests. The second builds the site,
exercises the actual WebAssembly ABI and every example, then drives the
editor and playground in Chrome. Set `CHROME_BIN` to another Chromium
executable. The browser tests use a temporary loopback server, reject
external requests and substitute a test clipboard.

[Analysis](analysis/) and [execution](engine/) run in separate Web Workers.
The [WebAssembly bridge](wasm/) passes UTF-8 JSON to a persistent Blood
sandbox with no host imports. An animation keeps its Luau closure between
frames. The [canvas host](canvas/) validates the drawing commands and the
[browser renderer](web/canvas.mjs) paints them. The [editor](ui/editor.js)
translates between CodeMirror positions and UTF-8 byte offsets. After
changing the editor or browser code, run `npm run build --prefix sandbox`.
