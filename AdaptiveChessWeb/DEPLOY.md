# Running the Self-Learning Engine without start.bat

The C++ engine can also run **inside the web page**. It is the same C++ code, compiled to
WebAssembly (`engine/sle_engine.js`). When that file is there, opening the page starts the engine:
no `start.bat`, no `.exe`, no localhost server.

GitHub compiles that file for you on every push (GitHub Actions), so you never need a compiler.

## Put it on GitHub Pages (one-time setup)

1. Push the whole project to your GitHub repository, including the hidden `.github` folder and the hidden
   `.gitattributes` file. `index.html` and `.github/` must be at the top of
   the repository (the workflow file is `.github/workflows/deploy-pages.yml`), as in this zip.
2. On GitHub, open the repository: **Settings → Pages → Build and deployment → Source: GitHub Actions**.
   GitHub Pages needs a public repository on a free account.
3. Open the **Actions** tab. The workflow "Build engine and deploy to GitHub Pages" runs on every
   push to `main` (or click **Run workflow**). It takes about 2–3 minutes.
4. When it is green, open the link it shows (`https://<your-name>.github.io/<repository>/`).
   The top bar shows **C++ engine (in browser)**: the engine is running.

What the bot learns is saved in that browser (the same browser keeps its progress; another browser or
device starts its own bot). Export / Import Stats move a bot between browsers or to the start.bat engine.

## Run it from your own PC without start.bat

1. In the **Actions** tab, open the latest run and download the artifact **sle_engine** (a zip with
   `sle_engine.js`).
2. Put `sle_engine.js` in a folder named `engine/` next to `index.html`.
3. Double-click `index.html`. The engine runs inside the page.
   (Opened as a file, browsers do not allow background threads, so the page may pause for up to
   2 seconds while the bot thinks. On GitHub Pages it runs in the background.)

## Which engine is used

| How the page is opened | Engine |
|---|---|
| GitHub Pages (or any web host) | C++ engine inside the page; the JavaScript engine if `engine/sle_engine.js` is missing. Never contacts localhost. |
| From your PC with `start.bat` (opens `http://localhost:8642/`) | The `start.bat` C++ server (your `learning_data.json`) |
| From your PC without `start.bat`, `engine/sle_engine.js` present | C++ engine inside the page |
| From your PC, neither | JavaScript browser engine |

## Build the engine file yourself (optional)

Install Emscripten (https://emscripten.org/docs/getting_started/downloads.html), activate it, then run
`bash engine_server/wasm/build_wasm.sh` from the project folder (where `index.html` is).
