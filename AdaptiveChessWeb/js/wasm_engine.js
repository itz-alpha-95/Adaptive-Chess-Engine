'use strict';
// =============================================================================
//  wasm_engine.js — the C++ Self-Learning Engine running inside the page (WebAssembly)
//
//  engine/sle_engine.js is the C++ engine compiled with Emscripten (GitHub Actions builds it,
//  see engine_server/wasm/build_wasm.sh). It answers the same requests as the C++ server
//  (/state, /move, /analyze, /learn, /review, /history, /import, /reset), so a deployed site
//  needs no start.bat and no localhost server.
//
//  - On a web server (GitHub Pages) it runs in a Web Worker: the page stays responsive.
//  - Opened as a local file (file://) browsers block workers, so it runs on the page itself.
//  - What the bot learns (data/learning_data.json + learning_history.csv in the engine's
//    memory) is saved in this browser and loaded again on the next visit.
// =============================================================================

const WasmEngine = (() => {
    const STORE_DATA = 'sleWasmLearningData';
    const STORE_HISTORY = 'sleWasmLearningHistory';
    const DATA_PATH = 'data/learning_data.json';
    const HISTORY_PATH = 'data/learning_history.csv';
    const CHANGES_FILES = { '/learn': 1, '/import': 1, '/reset': 1 };

    let mode = null;          // 'worker' | 'page'
    let worker = null, mod = null, starting = null, seq = 0;
    const pending = new Map();

    function savedFiles() {
        try { return { data: localStorage.getItem(STORE_DATA), history: localStorage.getItem(STORE_HISTORY) }; }
        catch (e) { return {}; }
    }
    function storeFiles(files) {
        if (!files) return;
        const put = (key, v) => {
            try { if (typeof v === 'string') localStorage.setItem(key, v); else localStorage.removeItem(key); } catch (e) {}
        };
        put(STORE_DATA, files.data);
        put(STORE_HISTORY, files.history);
    }
    function writeFiles(FS, files) {
        try { FS.mkdir('data'); } catch (e) {}
        if (files && typeof files.data === 'string') FS.writeFile(DATA_PATH, files.data);
        if (files && typeof files.history === 'string') FS.writeFile(HISTORY_PATH, files.history);
    }
    function readFiles(FS) {
        const read = p => { try { return FS.readFile(p, { encoding: 'utf8' }); } catch (e) { return null; } };
        return { data: read(DATA_PATH), history: read(HISTORY_PATH) };
    }

    function startWorker() {
        return new Promise((resolve, reject) => {
            let w;
            try { w = new Worker('js/wasm_worker.js'); } catch (e) { reject(e); return; }
            const fail = err => { clearTimeout(timer); try { w.terminate(); } catch (e) {} reject(err); };
            const timer = setTimeout(() => fail(new Error('the engine took too long to start')), 30000);
            w.onerror = ev => { if (ev && ev.preventDefault) ev.preventDefault(); fail(new Error(ev && ev.message || 'worker error')); };
            w.onmessage = ev => {
                const d = ev.data || {};
                if (d.type === 'ready') {
                    clearTimeout(timer);
                    worker = w;
                    mode = 'worker';
                    w.onmessage = onReply;
                    resolve(d.loaded);
                } else if (d.type === 'error') {
                    fail(new Error(d.message));
                }
            };
            w.postMessage({ type: 'init', files: savedFiles() });
        });
    }
    function onReply(ev) {
        const d = ev.data || {};
        if (d.type !== 'reply') return;
        storeFiles(d.files);
        const resolve = pending.get(d.id);
        if (resolve) { pending.delete(d.id); resolve(d.text); }
    }

    function startOnPage() {
        return new Promise((resolve, reject) => {
            const go = () => {
                if (typeof createSleModule !== 'function') { reject(new Error('engine/sle_engine.js did not load')); return; }
                createSleModule({ print: () => {}, printErr: () => {} }).then(m => {
                    mod = m;
                    writeFiles(m.FS, savedFiles());
                    const loaded = m.ccall('sle_init', 'number', [], []);
                    mode = 'page';
                    resolve(loaded === 1);
                }).catch(reject);
            };
            if (typeof createSleModule === 'function') { go(); return; }
            const s = document.createElement('script');
            s.src = 'engine/sle_engine.js';
            s.onload = go;
            s.onerror = () => reject(new Error('engine/sle_engine.js not found (build it with engine_server/wasm/build_wasm.sh)'));
            document.head.appendChild(s);
        });
    }

    // Start the engine once. Resolves true if saved learning data was loaded, rejects if the
    // compiled engine (engine/sle_engine.js) is not there.
    function start() {
        if (!starting) starting = startWorker().catch(() => startOnPage());
        return starting;
    }

    // One request, same as the HTTP server. Resolves with the JSON reply text.
    async function request(method, path, body) {
        await start();
        if (mode === 'worker') {
            return new Promise(resolve => {
                const id = ++seq;
                pending.set(id, resolve);
                worker.postMessage({ type: 'request', id, method, path, body: body || '' });
            });
        }
        await new Promise(r => setTimeout(r, 0));   // let the page show "thinking…" before the engine runs
        let text;
        try {
            text = mod.ccall('sle_request', 'string', ['string', 'string', 'string'], [method, path, body || '']);
        } catch (err) {
            text = JSON.stringify({ status: 'error', error: String(err && err.message || err) });
        }
        if (CHANGES_FILES[path]) storeFiles(readFiles(mod.FS));
        return text;
    }

    return { start, request, get mode() { return mode; } };
})();
