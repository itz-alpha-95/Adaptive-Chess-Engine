// =============================================================================
//  wasm_api.cpp — the Self-Learning Engine compiled to WebAssembly
//
//  The same C++ engine as engine_server.exe, but it runs inside the web page, so a deployed
//  site (GitHub Pages) needs no start.bat, no .exe and no localhost server.
//
//  The page calls sle_request("POST", "/move", "{...}") and gets the same JSON the HTTP server
//  would send for that request (see HttpServer.cpp). Learning data is written to the in-memory
//  file system (data/learning_data.json, data/learning_history.csv); the page saves those files
//  in the browser and writes them back before sle_init() on the next visit.
//
//  Build: engine_server/wasm/build_wasm.sh (Emscripten). GitHub Actions runs it on every push.
// =============================================================================
#include "../src/ChessRules.h"
#include "../src/Evaluator.h"
#include "../src/ChessEngine.h"
#include "../src/LearningSystem.h"
#include "../src/HttpServer.h"
#include <string>
#include <memory>

#ifdef __EMSCRIPTEN__
  #include <emscripten/emscripten.h>
#else
  #define EMSCRIPTEN_KEEPALIVE   // native test build
#endif

namespace {
const char* DATA_FILE = "data/learning_data.json";

std::unique_ptr<LearningSystem> g_learner;
std::unique_ptr<Evaluator> g_evaluator;
std::unique_ptr<ChessEngine> g_engine;
std::unique_ptr<HttpServer> g_api;
std::string g_reply;   // keeps the last reply alive until the next call
}

extern "C" {

// Load the learning data (if the page wrote it into the file system) and set up the engine.
// Returns 1 if saved learning data was loaded, 0 for a new beginner bot.
EMSCRIPTEN_KEEPALIVE int sle_init() {
    g_api.reset();
    g_engine.reset();
    g_learner.reset(new LearningSystem());
    g_learner->setDataPath(DATA_FILE);
    const bool loaded = g_learner->load();
    g_evaluator.reset(new Evaluator(g_learner->skill.weights()));
    g_engine.reset(new ChessEngine(*g_evaluator));
    g_engine->applySkill(g_learner->skill);
    g_api.reset(new HttpServer(*g_engine, *g_learner, 0));
    return loaded ? 1 : 0;
}

// One API request, exactly like the HTTP server: method "GET"/"POST", path "/state", "/move",
// "/analyze", "/learn", "/review", "/history", "/import", "/reset"; body is the JSON request.
EMSCRIPTEN_KEEPALIVE const char* sle_request(const char* method, const char* path, const char* body) {
    if (!g_api) sle_init();
    g_reply = g_api->handle(method ? method : "GET", path ? path : "/state", body ? body : "");
    return g_reply.c_str();
}

}  // extern "C"
