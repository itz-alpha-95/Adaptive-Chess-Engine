'use strict';
// =============================================================================
//  wasm_worker.js — runs the C++ engine (compiled to WebAssembly) in a background thread,
//  so the page stays responsive while it searches (up to 2 s a move) or reviews a game.
//  Messages: {type:'init', files} -> {type:'ready', loaded} | {type:'error', message}
//            {type:'request', id, method, path, body} -> {type:'reply', id, text, files?}
// =============================================================================

const DATA_PATH = 'data/learning_data.json';
const HISTORY_PATH = 'data/learning_history.csv';
const CHANGES_FILES = { '/learn': 1, '/import': 1, '/reset': 1 };   // requests that write the learning files
let mod = null;

function writeFiles(FS, files) {
    try { FS.mkdir('data'); } catch (e) {}
    if (files && typeof files.data === 'string') FS.writeFile(DATA_PATH, files.data);
    if (files && typeof files.history === 'string') FS.writeFile(HISTORY_PATH, files.history);
}
function readFiles(FS) {
    const read = p => { try { return FS.readFile(p, { encoding: 'utf8' }); } catch (e) { return null; } };
    return { data: read(DATA_PATH), history: read(HISTORY_PATH) };
}

self.onmessage = async function (e) {
    const d = e.data || {};
    if (d.type === 'init') {
        try {
            importScripts('../engine/sle_engine.js');
            mod = await createSleModule({ print: () => {}, printErr: () => {} });
            writeFiles(mod.FS, d.files);
            const loaded = mod.ccall('sle_init', 'number', [], []);
            self.postMessage({ type: 'ready', loaded: loaded === 1 });
        } catch (err) {
            self.postMessage({ type: 'error', message: String(err && err.message || err) });
        }
    } else if (d.type === 'request' && mod) {
        let text;
        try {
            text = mod.ccall('sle_request', 'string', ['string', 'string', 'string'], [d.method, d.path, d.body || '']);
        } catch (err) {
            text = JSON.stringify({ status: 'error', error: String(err && err.message || err) });
        }
        self.postMessage({ type: 'reply', id: d.id, text, files: CHANGES_FILES[d.path] ? readFiles(mod.FS) : null });
    }
};
