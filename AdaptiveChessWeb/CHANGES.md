# Self-Learning Engine v4.3 — a chess bot that starts as a beginner and learns from every game

## New in v4.3

- **One number sets how fast the bot learns: `LEARNING_SPEED`** in `engine_server/src/LearningSystem.h`
  (1.0 = normal, 0.5 = half as fast, 0.25 = four times slower, 2.0 = twice as fast). It multiplies the stat
  points of every game. The page reads the value from the engine and shows it under Skill Stats.
  Measured against the Club bot (1600) from a new beginner: at 1.0 the first win came in game 5 and it won
  every game from game 12; at 0.25 the first win came in game 16 and it won consistently from about game 26.
- **The engine recompiles by itself after you change its C++ code** (`engine_server/ensure_built.bat`, used by
  start.bat, train.bat, match.bat, test.bat and reset.bat). Before, train/match/test/reset looked for an old
  build marker and recompiled on every run.

- **v4.3.2 — start.bat opens the game from the engine itself: `http://localhost:8642/`.** Before, it opened
  `index.html` as a file, and current Chrome / Edge block or ask before a file page may talk to a program on
  your PC (localhost), so the game could show "C++ offline" although the engine was running. Now the C++
  server also serves the page, start.bat waits until the engine answers before opening the browser, and it
  closes an engine left running from before. The server also sends the header browsers ask for when the page
  is opened as a file (`Access-Control-Allow-Private-Network`). It serves only the page's own files (html,
  js, css, images, sounds), never source code or learning data. Build marker: `BUILD_4.3.2.stamp`, so
  start.bat recompiles once.
- **The engine moved from port 8080 to port 8642.** 8080 is used by other software (for example Oracle
  Database Express, whose page then opened instead of the game, and the game showed "C++ offline").
  start.bat and the game now also check that the program answering really is this engine.

- **The C++ engine can run inside the web page (no start.bat on a deployed site).** The same C++ code is
  compiled to WebAssembly (`engine/sle_engine.js`) by GitHub Actions (`.github/workflows/deploy-pages.yml`),
  which also publishes the site on GitHub Pages. Opening the Pages link starts the engine; what it learns is
  saved in the browser. A deployed page never contacts localhost. On your own PC, `start.bat` works as before.
  See **DEPLOY.md**. (C++: `HttpServer::handle()` answers a request without sockets;
  `engine_server/wasm/wasm_api.cpp` exposes it; `js/wasm_engine.js` + `js/wasm_worker.js` run it in the page.)

- **New name: Self-Learning Engine.** The knight logo (`assets/img/self-learning-engine.png`, plus a
  192 px copy for the tab/home-screen icon) is in the top bar, the browser tab and the
  Play window header ("Self-Learning Engine · AI Learning & Rating"). Every "Self-Learning Engine" / "the Self-Learning Engine" /
  "Self-Learning Engine" label in the page, console, review screen, C++ server and `.bat` files now says Self-Learning Engine.
  Saved games and learned stats in the browser are kept (same storage keys).
- **Every stat grows after every game.** Before, all of a game's stat points followed the coach's review, and
  stats the review rarely blamed (Development, Passed pawns, Bishop pair, Rook activity, Knight outposts) got
  0.00 points in most games, so they looked broken. Now **35% of each game's points is experience for every
  stat** (weaker stats get a bit more) and **65% still goes where the review says the bot lacked**. With 4 points
  per game every stat gains at least about +0.1 per game. (`LearningSystem::EXPERIENCE_SHARE` in C++,
  `EXPERIENCE_SHARE` in `js/engine.js`.)
- **Learning also works when the C++ engine is offline.** The browser reviews every move of the game (same
  rules: features after the best move vs the played move, unexplained losses -> Threat awareness + Calculation),
  awards the same points and updates Elo. Those games are sent to the C++ engine (`POST /import`) as soon as it
  starts, so nothing is lost. The top bar shows which engine is active.
- **Learns once per game.** Taking moves back after the game ended and finishing again does not award points twice.
- **Undo / Redo buttons below the board** (also **Ctrl+Z / Ctrl+Y**). Undo takes back your move and the bot's
  reply so it is your turn again; Redo replays them. The left-panel arrow buttons do the same. The Advantage
  Flow chart follows undo/redo. Disabled during Auto-Train.
- **Brain Learning Log is always visible and scrolls on its own** (it used to be squeezed to zero height at the
  bottom of the Play panel). Each entry now lists the stats that grew. In a new browser the log and charts are
  filled from the C++ engine's `learning_history.csv`.
- Polish: game status line under the board (whose turn, check, result, what the bot learned); the review screen
  shows what the bot learned; the console button moved to the top bar (it covered the Wipe button); the bot
  replies after 0.45 s; Auto-Train no longer opens a "You lost" review for the last bot-vs-bot game; the Recent
  Games list in Analysis can show games stored as PGN only; browser review runs without freezing the page.

- **Fixed: start.bat printed "[ERROR] Build failed" after a successful build.** The `.bat` files had Linux line
  endings (LF), which make cmd.exe lose its place after `call`. All `.bat` files now use Windows line endings
  (CRLF), `build.bat` / `start.bat` use `goto` instead of `if ( ) else ( )` blocks, and `.gitattributes` keeps
  CRLF when the project goes through GitHub.

- **Fixes from a full test of every feature (46 browser checks, 30 engine API checks):**
  - The page no longer marks the C++ engine "offline" while it is busy thinking (2 s per move) or reviewing a
    game. Before, the 4-second status check timed out during those and the next move could fall back to
    the weaker browser engine.
  - Stats imported, or memory wiped, while the C++ engine was off are now sent to the engine when it
    starts (before, the engine's old stats overwrote them).
  - Auto-Train games played without the C++ engine show "No review" in the Brain Learning Log instead of
    "Accuracy 0%".
  - Loading a FEN with Black to move (Analysis tab) makes the bot reply; before, the board stayed stuck.
  - Clicking a piece no longer draws every legal-move dot twice.
  - Saved-game names are shown exactly as typed (a name with `<` or `&` was read as HTML).
  - The console can be dragged by its title, not only by the empty part of its header.
  - The browser engine never reports an infinite evaluation when every move fails its safety check.

After updating, run `start.bat` once: it rebuilds the C++ engine (`BUILD_4.3.stamp`). Close any running
"Self-Learning Engine C++ Server" window first.


## v4.2: stat points per game follow a schedule

| Games played | Points per game |
|---|---|
| 1-50 | **4.0** (faster early learning) |
| 100 | 2.5 |
| 200 | 1.75 |
| 500 | 1.3 |
| 1000 | 1.15 |
| any number | always more than 1 |

Rule: 4 points while the bot has played fewer than 50 games, then `1 + 3 x 50 / games`.
The points shrink as the bot gets experienced, but never reach zero, and **no stat has a maximum**,
so the stats keep growing for as long as it plays. The Skill Stats panel shows how many points the next
game is worth; `learning_history.csv` has a `points_total` column.


## How to run

| What | Double-click | Same as |
|---|---|---|
| Play in the browser (server + page) | `start.bat` | `engine_server.exe` + open `index.html` |
| Move-generation self test | `engine_server\test.bat` | `engine_server.exe --perft` |
| Automated training (close the server first) | `engine_server\train.bat` | `engine_server.exe --train 30 --opp club` |
| Proof: brand-new beginner vs learned bot | `engine_server\match.bat` | `engine_server.exe --match 48 --a beginner` |
| Measure the sparring bots' Elo | — | `engine_server.exe --ladder 24` |
| Make the bot a beginner again | `engine_server\reset.bat` | `engine_server.exe --reset` |

The first run compiles the engine (`build.bat`, g++ from MSYS2 at `C:\msys64\ucrt64\bin`).
`start.bat` rebuilds automatically when `engine_server\BUILD_4.3.stamp` is missing.
Old learning files (v1/v2) are backed up as `learning_data_backup_vN.json` and the bot starts fresh.

Output files (in `engine_server\data\`):
- `learning_data.json` — Elo, W/L/D and the 13 skill levels (saved after every game)
- `learning_history.csv` — one row per game: result, Elo, ACPL, accuracy, mistakes, points per stat, levels
- `match_results.csv` — one row per match game

## Saving and loading the bot's stats (JSON)

**Export** / **Import** buttons are at the bottom of the *Brain Learning Log* (Play tab) and next to
*Wipe Bot Memory* (Train tab).
- Export asks the C++ engine for its current stats and downloads
  `self_learning_engine_stats_elo<Elo>_g<games>_<date>.json`: skill levels, Elo, W/L/D, the games played in this
  browser (with PGNs) and `historyCsv` (every game the engine has learned from, `GET /history`).
- Import sends the file to the C++ engine (`POST /import`), which saves it to `learning_data.json`
  straight away, so it survives restarts. `learning_data.json` itself can also be imported.
- Earlier, import only changed the page's copy and the engine overwrote it a few seconds later. Fixed.
- The engine console starts hidden (`>_ Console` button in the top bar).

## The skill model

13 stats. Every stat starts at **level 1** and has **no maximum**.

| Stat | What it measures in a position |
|---|---|
| Development | Knights/bishops off their home squares, castled king, no early queen |
| Center control | Pawns and minor pieces on the 16 central squares |
| Piece placement | Piece-square tables (good squares for each piece) |
| Mobility | Number of moves available (White minus Black) |
| King safety | Pawn shield, open files next to the king, attacked squares around it |
| Pawn structure | Doubled and isolated pawns |
| Passed pawns | Passed pawns, bigger bonus the further they are and in the endgame |
| Bishop pair | Having both bishops |
| Rook activity | Rooks on open / half-open files and on the 7th rank |
| Knight outposts | Knights on protected squares in enemy territory that pawns can't attack |
| Threat awareness | Own pieces attacked and undefended (hanging) |
| King attack | Own pieces close to the enemy king |
| **Calculation** | Search depth = 1 ply + 1 per 5 levels; capture search from level 2 (+1 ply per level, max 10) |

- **Knowledge weight = 2L / (L + 10)**: level 1 → 0.18, 5 → 0.67, **10 → 1.00 (full knowledge)**,
  20 → 1.33, 50 → 1.67, never above 2. Levels never stop growing, but each extra level helps a bit less,
  so no single stat can ever outweigh the value of the pieces.
- **Calculation has no cap either.** Each move has a **2-second time limit**: the bot searches 1, 2, 3 …
  plies and plays the best move of the deepest search it finished in time.
- A small random wobble is added to the bot's move choice while its average level is below 10
  (40 cp at level 0, 0 at level 10). It makes the beginner play like a human beginner and makes games vary.
- Material (piece values) is known from the start and is not a stat.

## How it learns (after EVERY game: win, loss or draw)

1. **Coach review.** The coach is the same engine at full knowledge searching 3 plies + captures. For every
   move of the game it finds the best move and how many centipawns the played move lost, and labels it
   brilliant / best / excellent / inaccuracy / mistake / blunder / missed win.
2. **Where did it lack?** For each of the bot's own mistakes (loss of at least 20 cp) it compares the
   position after the coach's move with the position after the bot's move, feature by feature. A feature
   that was better after the coach's move explains part of the loss (e.g. the bot's move left a piece
   hanging -> Threat awareness). Whatever the features cannot explain is a tactic the bot did not see
   -> Calculation.
3. **Stat points** (4 per game for the first 50 games, then fewer, never below 1; see the table above).
   35% is experience for every stat, in proportion to `10 / (10 + level)`; 65% is shared out in proportion to
   `need(stat) x 10 / (10 + level)`: stats that cost it the most grow fastest and weak stats catch up. No stat
   has a maximum. A game with nothing to fix gives practice points to every stat, mostly the weakest.
4. **Elo:** standard formula `R <- R + 32 (S - E)`, starting at 400. Opponent rating: the sparring bot's
   measured Elo in Auto-Train, or **Your rating** (Play tab, remembered) in games against you.

## Sparring bots (Auto-Train opponents)

The old sparring bots were a 1-ply browser bot that blundered on purpose, labelled 400–2400 Elo, so
their labels had nothing to do with their strength. Now every sparring bot is **the C++ engine at a fixed
skill level** (same 2-second time limit), and its Elo was **measured** in bot-vs-bot matches between
neighbouring levels, chained up from Beginner = 400 (`--ladder`, logs in `experiments/ladder/`):

| Sparring bot | Level | Search | Measured Elo |
|---|---|---|---|
| Beginner | 1 | 1-ply, captures 0 | 400 |
| Novice | 3 | 1-ply, captures 2 | 1010 |
| Club | 5 | 2-ply, captures 4 | 1600 |
| Expert | 10 | 3-ply, captures 9 | 1940 |
| Master | 15 | 4-ply, captures 10 | 2110 |
| Grandmaster | 20 | 5-ply, captures 10 | 2200 |

These are **bot-vs-bot ratings** on the same scale as the Self-Learning Engine's own Elo. Engines play much more
consistently than people, so the gaps are wider than between humans; they are not chess.com/FIDE ratings.
If the C++ engine is offline, Auto-Train falls back to the simple browser bot and says so in the log.

## Other polish in v4.1
- Auto-Train moves are animated and slower by default: Slow 1.2 s, **Normal 0.6 s (default)**, Fast 0.15 s,
  Instant (no animation). Board animation is slower (380 ms) and the bot waits 0.45 s before replying to you.
- Search: transposition table, killer moves and history heuristic. Same moves as before, 3–4× faster
  (depth 5 in about 0.7–2 s instead of 2–3 s), plus the per-move time limit.
- Skill bars run from 0 to 50 (they stretch further if a stat ever passes 50), the full-knowledge mark
  (level 10) sits at one fifth, and each bar's tooltip shows the level and the weight it gives.
- Console button has a text label (it used an online icon that was blank offline).

## Earlier fixes still included
- v4.0: coach review drives learning; game review overlay shows real accuracy/ACPL; Elo and ACPL chart;
  offline browser engine fixed (it produced NaN scores).
- v3.2: the server read only the board part of the FEN and thought White was always to move, so the engine
  never chose Black's moves in browser games; capture search; perft self-test; one request at a time;
  Auto-Train uses the C++ learner; `stockfish.js` and misleading labels removed.

## Measured learning result (v4.2 point rules, before the 35% experience share)

Full details and logs: `experiments/README.md`.

A brand-new beginner trained 30 games against the Club bot (1600):

| Games | Result vs Club | Avg ACPL | Search depth after |
|---|---|---|---|
| 1-10 | 3 W / 1 D / 6 L | 20.3 | 3-ply |
| 11-20 | 6 W / 3 D / 1 L | 8.9 | 5-ply |
| 21-30 | 9 W / 1 D / 0 L | 17.0 | aims for 7, reaches 5-6 in 2 s |

After training: learned bot vs a brand-new beginner **24/24**; learned bot vs the Club bot **15/16**.
