#!/usr/bin/env bash
# =============================================================================
#  Compile the C++ Self-Learning Engine to WebAssembly -> engine/sle_engine.js
#
#  The page (js/wasm_engine.js) loads that file and runs the engine itself, so a deployed site
#  needs no start.bat, no .exe and no localhost server.
#
#  Needs Emscripten (https://emscripten.org). GitHub Actions runs this script automatically
#  (.github/workflows/deploy-pages.yml). To build on your own PC: install emsdk, activate it,
#  then run:  bash engine_server/wasm/build_wasm.sh
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")/.."            # engine_server/
mkdir -p ../engine

em++ -std=c++17 -O3 -fexceptions -DSLE_NO_SOCKETS -I./src \
    src/ChessRules.cpp \
    src/Evaluator.cpp \
    src/ChessEngine.cpp \
    src/LearningSystem.cpp \
    src/HttpServer.cpp \
    src/Arena.cpp \
    src/Coach.cpp \
    wasm/wasm_api.cpp \
    -o ../engine/sle_engine.js \
    -fexceptions \
    -sMODULARIZE=1 \
    -sEXPORT_NAME=createSleModule \
    -sENVIRONMENT=web,worker \
    -sSINGLE_FILE=1 \
    -sALLOW_MEMORY_GROWTH=1 \
    -sSTACK_SIZE=8388608 \
    -sFORCE_FILESYSTEM=1 \
    -sEXPORTED_FUNCTIONS=_sle_init,_sle_request \
    -sEXPORTED_RUNTIME_METHODS=ccall,FS

echo "[SUCCESS] Built engine/sle_engine.js ($(wc -c < ../engine/sle_engine.js) bytes)"
