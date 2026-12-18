# mGBA Companions

External data files for the three second-screen companion features of the mGBA-for-Android app.

Both features are shown on the lower screen of dual-screen devices while a game is playing.

Nothing in this repository is program code for the app itself.

The app downloads the files it needs from here, per game, and caches them on the device.

This repository is a place for original companion data created by its own authors.

Copies or mirrors of other projects' packs do not belong here.

GBADuo-type packs are published by their author in the official repository (https://github.com/khumam/gba-duo-companions), and the app downloads those from there first; this repository is an additional source for packs written for it.

The GBA DS-type profiles here are the one exception in origin: they were extracted and transcribed from the original GBA DS project (GPLv3), and are credited as such below.

## Layout of this repository

- `gbads/` — GBA DS-type data: per-game map-capture profiles (JSON), split by region (`US/`, `JP/`, `EU/`), with `gbads/index.json` as the catalog.
- `gbduo/` — GBADuo-type data: per-game companion packs, split by region (`US/`, `JP/`, `EU/`), with `gbduo/index.json` as the catalog.
- `gbduo/template/` — a fill-in template pack that documents the pack format by example.
- `daisy/` — PokeDaisy-type data: per-game memory-layout data (JSON) for the read-only party / battle / map / guide / dex / bag / boxes / trainer-card display, with `daisy/index.json` as the catalog. This data was extracted from the PokeDaisy project under its license (GPLv3 with an additional attribution term); see the PokeDaisy-type section below and the `NOTICE` file.

## GBA DS-type: how it works

A second, silent emulator core runs beside the real game.

About once a second, and right after a room change, the live game's state is copied into the second core.

The second core presses the game's map button there, waits for the map screen to settle, and records a short loop of frames.

The game being played is never paused or touched.

A capture is only shown after two checks pass on the second core: memory probes that hold only while the map screen is open, and fixed pixels of the map screen.

When the player returns to the title or a menu, the capture is forgotten.

## GBA DS-type: profile format

One JSON file per game.

The fields mirror the per-game data the original GBA DS keeps compiled into itself (game codes, the map-button sequence, the validation addresses and pixel values, the capture timing).

- `format` — always `1`.
- `title` — the game's title (display only).
- `codes` — the 4-letter game codes (ROM header offset 0xAC) this profile is for.
- `crcs` — optional whole-ROM CRC32 values (hex strings); when present, a code match must also match a CRC.
- `open` — the button sequence that opens the map: a list of steps, each `{ "keys": [...], "frames": n }`. Key names are `A`, `B`, `SELECT`, `START`, `RIGHT`, `LEFT`, `UP`, `DOWN`, `R`, `L`. An empty `keys` list is a wait.
- `openPoke` — optional `{ "addr", "value" }`: one byte written on the second core before `open` runs.
- `openAltIf` / `openAlt` — optional alternate open sequence, used when the `openAltIf` memory probes match instead.
- `open2If` / `open2Delay` / `open2` — optional second sequence pressed after the map is up (for example to zoom out), when the `open2If` probes match, after waiting `open2Delay` frames.
- `settleMax` — maximum frames to wait for the map screen to appear and settle.
- `openWithin` — if the map is not up within this many frames, the open sequence is pressed again (up to `openTries` presses). `0` disables re-pressing.
- `openTries` — maximum number of open presses (default `1`).
- `stableFrames` — consecutive frames that must stay within `maxDiff` changed pixels for the screen to count as settled.
- `maxDiff` — changed-pixel budget between consecutive frames while settling.
- `interval` — frames between captures for this game (`0` = the default of 60, about once a second).
- `crop` — `{ "x", "y", "w", "h" }`: the part of the 240x160 screen that is shown.
- `mem` — memory probes that must all match on the second core while the map screen is open.
- `live` — memory probes that must all match on the live game before a capture is tried at all.
- `menu` — memory probes that mean "back at the title or a menu": the capture is forgotten.
- `room` — room-key probes (`{ "addr", "size" }` only): when any of their values changes on the live game, a capture is taken straight away.
- `probes` — fixed pixels of the map screen: `{ "x", "y", "rgb" }` with `rgb` as `0xRRGGBB`.
- `minProbes` — how many of the pixel probes must match (`0` = all of them).
- `tolerance` — per-channel colour tolerance for pixel probes and the foreground count.
- `bgColor` / `minForeground` — when `minForeground` is above 0, at least that many pixels inside the crop must differ from `bgColor`.
- `animFrames` / `animStep` — the recorded frame loop: up to 16 frames, taken `animStep` frames apart, so blinking markers animate.
- `dimWhenUnavailable` — dim the last capture while the map cannot be opened.
- `captureLayers` — optional BG layer mask (bit 0 = BG0): only these layers are kept in the capture, over the backdrop colour.
- `captureBack` — optional backdrop colour (BGR555) used with `captureLayers` (default black).
- `variants` — other releases of the same game: `{ "code", "memShift" }`. `memShift` is added to every probe address for that release.

A memory probe is `{ "addr", "mask", "value", "size" }`, with optional `"alt"` and `"range"`.

A probe matches when the value read at `addr` (`size` bytes, 1, 2 or 4), ANDed with `mask`, equals `value`.

When `"alt"` is present, matching `alt` also counts as a match.

When `"range": true` is present, any masked value between `value` and `alt` (inclusive) matches.

Regional releases that reuse another region's profile have a small stub file in their own region folder: `{ "format": 1, "variantOf": "../US/<file>.json", "code": "...", "memShift": n }`.

`gbads/index.json` lists every profile file with the game codes it covers (base codes and variant codes), so the app can find the file for a game without downloading all of them.

Some games of the original GBA DS are not in this format: games whose second screen is composed by dedicated code (for example Golden Sun, The Minish Cap, Tactics Ogre), games that split their HUD, and the pinball games that show a tall table.

Those mechanisms are not part of the map-capture data format.

The profile data in `gbads/` was transcribed from the GBA DS project (GPLv3, https://github.com/kyannon/gba-ds).

## GBADuo-type: how it works

Each game can have a companion pack: a folder with a manifest, a layout, an optional stylesheet, and a Lua script.

The script's `update()` runs several times a second, reads the game's memory, and returns the values the layout displays.

Game events can switch the displayed page by themselves.

Taps on the lower screen can also write back into the game, under the write rules below.

## GBADuo-type: pack format

The pack format is the GBADuo pack format (https://github.com/khumam/gba-duo), formatVersion 1 to 5, so packs written for GBADuo work here and packs written here work in GBADuo.

The packs published for GBADuo live in the official repository (https://github.com/khumam/gba-duo-companions), and the app downloads them from there first.

Packs placed in `gbduo/` here must be original works by their own authors, one folder per pack under its region folder, registered in `gbduo/index.json`.

Do not copy or mirror packs from the official repository or from anywhere else into this repository.

A pack folder contains:

- `manifest.json` — the pack's identity and targets.
- `layout.json` — the widget tree.
- `main.lua` — the script (the file name comes from the manifest's `script` field).
- `style.css` — optional styles (the manifest's `styles` list).
- Optional extra Lua modules (loaded with `pack.require`) and image assets.

### manifest.json

- `id` — pack id (`a-z`, `0-9`, `-`, up to 64 characters).
- `name`, `version`, `author` — display strings.
- `formatVersion` — 1 to 5. `styles` needs 2 or later, `permissions` needs 3 or later, `gameScript` needs 4 or later, `match.variants` needs 5 or later.
- `match.gameCode` — the list of 4-letter game codes the pack targets.
- `match.crc32` — optional list of whole-ROM CRC32 values (hex strings); when present, the code match must also match a CRC.
- `match.variants` — optional per-build variants: `{ "id", "gameCode", "version", "crc32" }`. The first variant that fits the running ROM is handed to the script as `game.variant`.
- `tickHz` — how often `update()` runs (1 to 30, default 4).
- `layout` — the layout file (default `layout.json`).
- `script` — the main Lua file (optional).
- `gameScript` — optional `game.lua`, run against the game itself every frame (formatVersion 4+).
- `styles` — CSS files, applied in order after the built-in styles.
- `permissions` — what the pack may do beyond reading. The only defined permission is `"memory-write"`. An unknown permission makes the manifest invalid.
- `values` — named memory reads the layout can bind to without a script: each entry is `{ "addr" }` or `{ "ptr", "offset" }`, plus `"type"` (`u8`, `s8`, `u16`, `s16`, `u32`, `s32`), optional `"mask"` and `"shift"`.
- `screen` — the design size the pack was drawn for: `{ "width", "height", "fit" }` (`fit` is `"contain"` or `"native"`; default 538x468, `contain`).

A pack whose game code matches but whose CRC list does not is not used.

Another region's pack (same first three letters of the game code) is offered after a warning, unless the manifest pins CRC32s.

### The Lua script

- `update(ui)` returns a table of values for the layout. Returning a `ui` entry (for example `{ ui = { navigate = "detail" } }`) makes the app apply those UI actions, so game events can switch pages.
- `actions.<name>(...)` runs when the player taps something whose `onClick` calls it. It may return UI actions in the same shape as `onClick` values.
- `mem.u8/u16/u32(addr)`, `mem.s8/s16/s32(addr)` — read the game's memory (ROM included).
- `mem.read(addr, n)` — read up to 64 KB as a string.
- `mem.write8/16/32(addr, value)`, `mem.write(addr, bytes)` — write to the game, under the write rules below.
- `gfx.decode{...}`, `gfx.tilemap{...}`, `gfx.sprite{...}`, `gfx.layers{...}` — build pictures from the game's own tiles and palettes at run time, returned as `"gfx:..."` image keys for the layout's image widgets. Pictures are at most 256x256 px (tilemap pictures 512x512); colour 0 is transparent.
- `input.confirm()` — queue one A press, under the same rules as writes.
- `pack.require(name)` — load `<pack folder>/<name>.lua` once and return its result.
- Limits: 1M Lua instructions and 25 ms per call (5M and 250 ms while loading), 16 MB of script memory. Errors are logged and the screen keeps its last state.

### Write rules

All of these are enforced by the app:

- The manifest must declare the `"memory-write"` permission.
- Writes are only possible while a tap action (`actions.<name>`) runs — never from `update()`, `init()` or the top level.
- Only RAM can be written: GBA EWRAM (0x02000000-0x0203FFFF) and IWRAM (0x03000000-0x03007FFF); GB/GBC WRAM (0xC000-0xDFFF) and HRAM (0xFF80-0xFFFE). Mirrors are refused, and a write must fit inside one region.
- At most 64 bytes per call and 256 bytes per tap.
- The global "packs can change games" setting must be on; the player is asked once per pack and game, and the app makes a save state before the first write (loadable as "Before pack changes").
- Every write is logged.

### layout.json

Widgets: `column`, `row`, `box`, `text`, `image`, `bar`, `list`, `tabs`, `pages`, `button`, `spacer`, `input`.

Bindings: `"$path"` reads a value from the script's data; `"{field}"` in text is a template (`{@index}` inside lists, `{ui.x}` for UI state).

`visibleIf` hides a widget when its value is empty; `classIf` adds classes by value; `bindStyle` applies style properties from data.

`onClick` actions: `set`, `navigate`, `back`, `call`, `zoom` — one object, or a list applied in order.

`pages` holds several pages with an `initial` page; `navigate` and `back` move through them with a history.

`tabs` shows one tab's content at a time; `list` repeats its `template` for each item of a bound list.

### style.css

Real CSS syntax: type, class and id selectors, compounds, descendant and child combinators, `:root`, `:empty`, `:first-child`, `:last-child`, `:nth-child()`, `:pressed`, `:active`, `:disabled`, `:dragging`, `:drop-over`.

The cascade is: built-in styles, then the pack's sheets in order (specificity, then order), then inline `style`, then `bindStyle`. `!important` is ignored.

Supported properties cover flexbox layout, grid (including `repeat`, `minmax`, `auto-fill`, `auto-fit`), positioning, the box model, backgrounds (including `linear-gradient`), borders, opacity, `box-shadow` (first shadow only), transforms, transitions (opacity, colours, transform, width, height), the text group, `object-fit`, `image-rendering` and `accent-color`.

Units: `px`, `%`, `em`, `rem`, `vw`, `vh`, `vmin`, `vmax`, plus `calc()`, `min()`, `max()`, `clamp()`, custom properties and `var()`.

`@media` (width, height, orientation, aspect-ratio, including range syntax and nesting) and `@font-face` are supported.

Unsupported constructs (`@keyframes`, `filter`, radial gradients, sibling combinators, attribute selectors) are skipped with a warning in the log.

## PokeDaisy-type: how it works

For the Pokémon games listed in `daisy/index.json`, the app reads the running game's memory directly (about once a second) and shows a read-only, game-style display on the lower screen: PARTY (stats, moves, IVs/EVs), BATTLE (opens by itself during a battle, with type effectiveness and the opponent's whole party), MAP (current map and position), GUIDE (wild encounters of the current area for Generation 3; a progress summary for Generations 1 and 2), DEX (caught / seen), BAG, BOXES, and the trainer CARD.

Which screens a game gets is recorded per game in `daisy/index.json` (`screens`).

The app never writes to the game for this feature.

Games are identified exactly as the original identifies them: GB/GBC games by whole-ROM SHA-1; GBA retail games by game code plus the revision byte at ROM offset 0xBC; GBA hacks by exact SHA-1.

## PokeDaisy-type: data format

- `daisy/index.json` — the catalog: one entry per game (`id`, `title`, `system`, `gen`, `config`, `sha1s`, optional `codes`, `screens`, `names`, optional `retailVariant` / `retailEn`), plus `shinyRetailSha1s` and the attribution string.
- `daisy/gen3/<config>.json` — Generation 3 memory layouts (save-block pointers, party / battle / PC-storage layouts, bag variants, guide tables, trainer card), converted from the original's TOML game data.
- `daisy/gen1.json` / `daisy/gen2.json` — Generation 1 / 2 memory layouts and Pokédex tables, converted from the original's reader data.
- `daisy/names/<table>.json` — per-game name tables (species, items, moves with type and power, map sections).
- `daisy/exp.json` — growth-rate assignments and the six experience tables.

## PokeDaisy-type: license and attribution

Based on PokeDaisy by Lidor Itzhari - https://github.com/lidor30/pokedaisy

PokeDaisy is licensed under the GNU General Public License v3, with an additional term under GPLv3 section 7(b) requiring that attribution to be preserved in the NOTICE file, in the documentation, and in the app's legal notices.

The data under `daisy/` was extracted and converted from PokeDaisy's game data under that license.

The original project does not distribute these data files separately (it is a standalone app), so there is no upstream file source to prefer; this repository is the distribution point for the converted data, under the same license terms.

## Japanese / 日本語

# mGBA コンパニオン

mGBA-for-Android アプリの、3 つの下画面コンパニオン機能のための外部データファイルです。

どちらの機能も、ゲームのプレイ中に 2 画面端末の下画面へ表示します。

このリポジトリには、アプリ自体のプログラムは含まれていません。

アプリは、ゲームごとに必要なファイルをここからダウンロードし、端末にキャッシュします。

このリポジトリは、作者本人が作ったオリジナルのコンパニオンデータを置く場所です。

他のプロジェクトのパックの複製・ミラーは置きません。

GBADuo 型のパックは、作者本人の公式リポジトリ（https://github.com/khumam/gba-duo-companions）で公開されており、アプリはまずそちらから取得します。このリポジトリは、このアプリのために書かれたパックの追加の取得元です。

GBA DS 型のプロファイルは例外で、原本（GPLv3）から抽出・書き起こしたもので、下記のとおり帰属表示をしています。

## このリポジトリの構成

- `gbads/` — GBA DS 型のデータ：ゲームごとのマップ取り込みプロファイル（JSON）。地域別（`US/`、`JP/`、`EU/`）に分け、`gbads/index.json` が目録です。
- `gbduo/` — GBADuo 型のデータ：ゲームごとのコンパニオンパック。地域別（`US/`、`JP/`、`EU/`）に分け、`gbduo/index.json` が目録です。
- `gbduo/template/` — パック形式を例で示す、記入用テンプレートパックです。
- `daisy/` — PokeDaisy 型のデータ：読み取り専用の手持ち／バトル／マップ／ガイド／図鑑／バッグ／ボックス／トレーナーカード表示のための、ゲームごとのメモリレイアウトデータ（JSON）。`daisy/index.json` が目録です。このデータは PokeDaisy プロジェクトから、そのライセンス（GPLv3 と帰属表示の追加条項）のもとで抽出したものです。下記の PokeDaisy 型の節と `NOTICE` ファイルをご覧ください。

## GBA DS 型：仕組み

本体のゲームの横で、もう 1 つのエミュレータコアを無音で動かします。

約 1 秒ごとと、部屋が切り替わった直後に、本体ゲームの状態を 2 つ目のコアへコピーします。

2 つ目のコアでマップボタンを押し、マップ画面が落ち着いたところで、短いフレームループを取り込みます。

プレイ中のゲームが止まったり、触れられたりすることはありません。

取り込みは、2 つ目のコアで 2 つの検証が通ったときだけ表示します：マップ画面を開いている間だけ成り立つメモリの値と、マップ画面の固定ピクセルです。

タイトルやメニューに戻ると、取り込みは忘れられます。

## GBA DS 型：プロファイル形式

ゲームごとに JSON ファイル 1 つです。

項目は、原本 GBA DS が内部にコンパイルして持つゲーム別データ（ゲームコード、マップボタンの手順、検証用アドレスとピクセル値、取り込みのタイミング）をそのまま写したものです。

- `format` — 常に `1`。
- `title` — ゲームのタイトル（表示用）。
- `codes` — このプロファイルが対象とする 4 文字のゲームコード（ROM ヘッダー 0xAC から）。
- `crcs` — 任意。ROM 全体の CRC32（16 進文字列）。ある場合は、コードの一致に加えて CRC の一致も必要です。
- `open` — マップを開くボタンの手順。各ステップは `{ "keys": [...], "frames": n }`。キーの名前は `A`、`B`、`SELECT`、`START`、`RIGHT`、`LEFT`、`UP`、`DOWN`、`R`、`L`。`keys` が空なら待ちです。
- `openPoke` — 任意。`{ "addr", "value" }`：`open` の前に 2 つ目のコアへ書き込む 1 バイト。
- `openAltIf` / `openAlt` — 任意。`openAltIf` のメモリプローブが一致したときに使う、別の開き方。
- `open2If` / `open2Delay` / `open2` — 任意。マップが出た後に押す 2 番目の手順（全体表示への切り替えなど）。`open2If` が一致したとき、`open2Delay` フレーム待ってから押します。
- `settleMax` — マップ画面が出て落ち着くまで待つ最大フレーム数。
- `openWithin` — このフレーム数以内にマップが出なければ、開く手順をもう一度押します（最大 `openTries` 回）。`0` で再押しなし。
- `openTries` — 開く手順を押す最大回数（既定 `1`）。
- `stableFrames` — 画面が落ち着いたとみなすために必要な、変化が `maxDiff` 以内に収まる連続フレーム数。
- `maxDiff` — 落ち着き判定での、連続フレーム間の変化ピクセル数の上限。
- `interval` — このゲームの取り込み間隔（フレーム）。`0` は既定の 60（約 1 秒）。
- `crop` — `{ "x", "y", "w", "h" }`：240x160 の画面のうち表示する部分。
- `mem` — マップ画面を開いている間、2 つ目のコアで全て一致しなければならないメモリプローブ。
- `live` — 取り込みを試みる前に、本体ゲームで全て一致しなければならないメモリプローブ。
- `menu` — 「タイトルやメニューに戻った」を意味するメモリプローブ。取り込みは忘れられます。
- `room` — 部屋キーのプローブ（`{ "addr", "size" }` のみ）。本体ゲームでいずれかの値が変わると、すぐに取り込みます。
- `probes` — マップ画面の固定ピクセル：`{ "x", "y", "rgb" }`、`rgb` は `0xRRGGBB`。
- `minProbes` — ピクセルプローブのうち一致が必要な数（`0` = 全て）。
- `tolerance` — ピクセルプローブと前景カウントの、チャンネルごとの色の許容差。
- `bgColor` / `minForeground` — `minForeground` が 0 より大きいとき、切り出し範囲の中で `bgColor` と異なるピクセルがその数以上必要です。
- `animFrames` / `animStep` — 取り込むフレームループ：最大 16 枚、`animStep` フレームおき。点滅するマーカーが動いて見えます。
- `dimWhenUnavailable` — マップを開けない間、最後の取り込みを暗く表示します。
- `captureLayers` — 任意。BG レイヤーのマスク（ビット 0 = BG0）。取り込みに残すレイヤーで、背景色の上に重ねます。
- `captureBack` — 任意。`captureLayers` と使う背景色（BGR555、既定は黒）。
- `variants` — 同じゲームの別リリース：`{ "code", "memShift" }`。`memShift` は、そのリリース用の全プローブアドレスに加算されます。

メモリプローブは `{ "addr", "mask", "value", "size" }` で、任意で `"alt"` と `"range"` が付きます。

プローブは、`addr` から読んだ値（`size` バイト、1・2・4）に `mask` をかけたものが `value` と一致したときに一致します。

`"alt"` があるときは、`alt` との一致も一致として扱います。

`"range": true` があるときは、`value` から `alt` までの範囲（両端を含む）なら一致します。

別地域のプロファイルを流用する地域別リリースには、その地域のフォルダに小さい参照ファイルがあります：`{ "format": 1, "variantOf": "../US/<ファイル>.json", "code": "...", "memShift": n }`。

`gbads/index.json` は、全プロファイルファイルと、それがカバーするゲームコード（基本コードとバリアントのコード）の一覧です。

アプリはこれで、全部をダウンロードしなくてもゲームのファイルを見つけられます。

原本 GBA DS のゲームのうち、この形式に入っていないものがあります：下画面を専用コードで組み立てるゲーム（例：黄金の太陽、ゼルダの伝説 ふしぎのぼうし、タクティクスオウガ外伝）、HUD を分割するゲーム、背の高い盤面を表示するピンボールゲームです。

これらの仕組みは、マップ取り込みのデータ形式には含まれません。

`gbads/` のプロファイルデータは、GBA DS プロジェクト（GPLv3、https://github.com/kyannon/gba-ds）から書き写したものです。

## GBADuo 型：仕組み

ゲームごとにコンパニオンパック（マニフェスト、レイアウト、任意のスタイルシート、Lua スクリプトのフォルダ）を持てます。

スクリプトの `update()` が 1 秒に数回動き、ゲームのメモリを読んで、レイアウトが表示する値を返します。

ゲーム側の出来事で、表示ページが自動で切り替わることもあります。

下画面のタップで、ゲーム側へ書き戻すこともできます（書き込みの決まりは下記）。

## GBADuo 型：パック形式

パック形式は GBADuo のパック形式（https://github.com/khumam/gba-duo、formatVersion 1〜5）そのもので、GBADuo 用に書かれたパックがここでも動き、ここで書いたパックが GBADuo でも動きます。

GBADuo 用に公開されているパックは公式リポジトリ（https://github.com/khumam/gba-duo-companions）にあり、アプリはまずそちらから取得します。

ここ `gbduo/` に置くパックは、作者本人が作ったオリジナルのものに限り、地域フォルダの下にパックごとのフォルダで置き、`gbduo/index.json` に登録します。

公式リポジトリや他の場所のパックを、複製・ミラーしてここに置かないでください。

パックフォルダの中身：

- `manifest.json` — パックの識別と対象。
- `layout.json` — ウィジェットの木。
- `main.lua` — スクリプト（ファイル名はマニフェストの `script` 項目で決まります）。
- `style.css` — 任意のスタイル（マニフェストの `styles` 一覧）。
- 任意の追加 Lua モジュール（`pack.require` で読み込む）と画像素材。

### manifest.json

- `id` — パック ID（`a-z`、`0-9`、`-`、最大 64 文字）。
- `name`、`version`、`author` — 表示用の文字列。
- `formatVersion` — 1〜5。`styles` には 2 以上、`permissions` には 3 以上、`gameScript` には 4 以上、`match.variants` には 5 以上が必要です。
- `match.gameCode` — 対象とする 4 文字のゲームコードの一覧。
- `match.crc32` — 任意。ROM 全体の CRC32（16 進文字列）の一覧。ある場合は、コードの一致に加えて CRC の一致も必要です。
- `match.variants` — 任意。ビルドごとのバリアント：`{ "id", "gameCode", "version", "crc32" }`。動いている ROM に合う最初のバリアントが、スクリプトへ `game.variant` として渡されます。
- `tickHz` — `update()` の実行頻度（1〜30、既定 4）。
- `layout` — レイアウトファイル（既定 `layout.json`）。
- `script` — メインの Lua ファイル（任意）。
- `gameScript` — 任意の `game.lua`。ゲーム自体に対して毎フレーム実行されます（formatVersion 4 以上）。
- `styles` — CSS ファイル。組み込みスタイルの後に、順番に適用されます。
- `permissions` — 読み取り以外にパックができること。定義済みの権限は `"memory-write"` だけです。未知の権限があるマニフェストは無効です。
- `values` — スクリプトなしでレイアウトから参照できる、名前付きのメモリ読み取り。各項目は `{ "addr" }` または `{ "ptr", "offset" }` に `"type"`（`u8`、`s8`、`u16`、`s16`、`u32`、`s32`）を付け、任意で `"mask"` と `"shift"` が付きます。
- `screen` — パックが描かれた設計サイズ：`{ "width", "height", "fit" }`（`fit` は `"contain"` または `"native"`、既定は 538x468 で `contain`）。

ゲームコードが一致しても CRC の一覧に無ければ、そのパックは使われません。

別地域のパック（ゲームコードの先頭 3 文字が同じ）は、マニフェストが CRC32 を固定していない限り、警告の後に提示されます。

### Lua スクリプト

- `update(ui)` は、レイアウト用の値の表を返します。`ui` 項目を返す（例：`{ ui = { navigate = "detail" } }`）と、アプリがその UI 操作を適用するので、ゲーム側の出来事でページを切り替えられます。
- `actions.<名前>(...)` は、`onClick` がそれを呼ぶものをプレイヤーがタップしたときに動きます。戻り値として、`onClick` と同じ形の UI 操作を返せます。
- `mem.u8/u16/u32(addr)`、`mem.s8/s16/s32(addr)` — ゲームのメモリ（ROM を含む）を読みます。
- `mem.read(addr, n)` — 最大 64 KB を文字列として読みます。
- `mem.write8/16/32(addr, value)`、`mem.write(addr, bytes)` — ゲームへ書き込みます（下記の書き込みの決まりに従います）。
- `gfx.decode{...}`、`gfx.tilemap{...}`、`gfx.sprite{...}`、`gfx.layers{...}` — ゲーム自身のタイルとパレットから実行時に絵を作り、レイアウトの image ウィジェット用の `"gfx:..."` 画像キーとして返します。絵は最大 256x256 px（タイルマップの絵は 512x512）、色 0 は透明です。
- `input.confirm()` — A ボタンの押しを 1 回予約します（書き込みと同じ決まり）。
- `pack.require(名前)` — `<パックフォルダ>/<名前>.lua` を 1 回だけ読み込み、結果を返します。
- 制限：呼び出しごとに Lua 命令 100 万回かつ 25 ms（読み込み時は 500 万回かつ 250 ms）、スクリプトのメモリは 16 MB。エラーはログに残り、画面は最後の状態を保ちます。

### 書き込みの決まり

以下は全てアプリ側で強制します：

- マニフェストに `"memory-write"` 権限の宣言が必要です。
- 書き込みは、タップのアクション（`actions.<名前>`）が動いている間だけ可能です。`update()`、`init()`、トップレベルからはできません。
- 書き込めるのは RAM だけです：GBA の EWRAM（0x02000000-0x0203FFFF）と IWRAM（0x03000000-0x03007FFF）、GB・GBC の WRAM（0xC000-0xDFFF）と HRAM（0xFF80-0xFFFE）。ミラーは拒否され、書き込みは 1 つの領域内に収まらなければなりません。
- 1 回の呼び出しで最大 64 バイト、1 回のタップで最大 256 バイト。
- 全体の設定「パックがゲームを変更できること」がオンでなければならず、プレイヤーへはパックとゲームごとに 1 回確認し、アプリは最初の書き込みの前にセーブステートを作ります（「パックの変更前」として読み込めます）。
- 全ての書き込みはログに残ります。

### layout.json

ウィジェット：`column`、`row`、`box`、`text`、`image`、`bar`、`list`、`tabs`、`pages`、`button`、`spacer`、`input`。

バインディング：`"$path"` はスクリプトのデータから値を読み、`"{field}"` はテキストのテンプレートです（リスト内では `{@index}`、UI の状態は `{ui.x}`）。

`visibleIf` は値が空のときにウィジェットを隠し、`classIf` は値でクラスを付け、`bindStyle` はデータからスタイルプロパティを適用します。

`onClick` のアクション：`set`、`navigate`、`back`、`call`、`zoom`。1 つのオブジェクト、または順番に適用される一覧。

`pages` は複数のページを持ち、`initial` が最初のページです。`navigate` と `back` は履歴を持って移動します。

`tabs` は一度に 1 つのタブの中身だけを表示し、`list` は結び付けられた一覧の各項目に `template` を繰り返します。

### style.css

本物の CSS 構文です：タイプ・クラス・ID セレクタ、複合セレクタ、子孫・子セレクタ、`:root`、`:empty`、`:first-child`、`:last-child`、`:nth-child()`、`:pressed`、`:active`、`:disabled`、`:dragging`、`:drop-over`。

カスケードは、組み込みスタイル、パックのシート（詳細度、次に順番）、インラインの `style`、`bindStyle` の順です。`!important` は無視されます。

対応プロパティは、flexbox レイアウト、グリッド（`repeat`、`minmax`、`auto-fill`、`auto-fit` を含む）、配置、ボックスモデル、背景（`linear-gradient` を含む）、枠線、不透明度、`box-shadow`（最初の影のみ）、変形、トランジション（不透明度、色、変形、幅、高さ）、テキスト一式、`object-fit`、`image-rendering`、`accent-color` です。

単位：`px`、`%`、`em`、`rem`、`vw`、`vh`、`vmin`、`vmax` と、`calc()`、`min()`、`max()`、`clamp()`、カスタムプロパティ、`var()`。

`@media`（幅、高さ、向き、アスペクト比。範囲構文と入れ子を含む）と `@font-face` に対応します。

対応しない構文（`@keyframes`、`filter`、放射グラデーション、兄弟セレクタ、属性セレクタ）は、ログに警告を残して読み飛ばします。

## PokeDaisy 型：仕組み

`daisy/index.json` に載っているポケモンのゲームでは、アプリが動いているゲームのメモリを直接読み（約 1 秒ごと）、読み取り専用のゲーム風表示を下画面に出します：手持ち（能力・技・個体値・努力値）、バトル（バトル中に自動で開く。相性と相手の全手持ち）、マップ（今のマップと位置）、ガイド（第 3 世代は今いる場所の野生の出現、第 1・第 2 世代は進行状況のまとめ）、図鑑（捕まえた数・見た数）、バッグ、ボックス、トレーナーカードです。

どの画面がそのゲームに出るかは、`daisy/index.json` のゲームごとの `screens` に記録されています。

この機能でアプリがゲームへ書き込むことはありません。

ゲームの識別は原本と全く同じです：GB・GBC は ROM 全体の SHA-1、GBA の通常版はゲームコードと ROM オフセット 0xBC のリビジョンバイト、GBA のハックロムは SHA-1 の完全一致です。

## PokeDaisy 型：データ形式

- `daisy/index.json` — 目録：ゲームごとの項目（`id`、`title`、`system`、`gen`、`config`、`sha1s`、任意の `codes`、`screens`、`names`、任意の `retailVariant`／`retailEn`）と、`shinyRetailSha1s`、帰属表示の文字列。
- `daisy/gen3/<config>.json` — 第 3 世代のメモリレイアウト（セーブブロックのポインタ、手持ち／バトル／PC ストレージのレイアウト、バッグの方式、ガイドの表、トレーナーカード）。原本の TOML ゲームデータから変換したものです。
- `daisy/gen1.json`／`daisy/gen2.json` — 第 1・第 2 世代のメモリレイアウトと図鑑の表。原本のリーダーのデータから変換したものです。
- `daisy/names/<table>.json` — ゲームごとの名前の表（ポケモン、道具、技とそのタイプ・威力、マップの区分）。
- `daisy/exp.json` — 成長タイプの割り当てと、6 種類の経験値表。

## PokeDaisy 型：ライセンスと帰属表示

Based on PokeDaisy by Lidor Itzhari - https://github.com/lidor30/pokedaisy

PokeDaisy は GNU General Public License v3 でライセンスされ、GPLv3 第 7 条 (b) に基づく追加条項として、上記の帰属表示を NOTICE ファイル、説明文書、アプリの法的表示に残すことが求められています。

`daisy/` 以下のデータは、そのライセンスのもとで PokeDaisy のゲームデータから抽出・変換したものです。

原本プロジェクトはこのデータファイルを単独では配布していない（単体のアプリです）ため、優先すべき本家のファイル取得元はありません。このリポジトリが、変換済みデータの配布場所であり、同じライセンス条件のもとで配布します。
