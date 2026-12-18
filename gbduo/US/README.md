# GBADuo-type packs by region

Companion packs for the GBADuo-type feature live here, one folder per region:

- `US/` — packs whose target game codes are the USA releases
- `JP/` — packs whose target game codes are the Japanese releases
- `EU/` — packs whose target game codes are the European releases

Each pack is a folder containing `manifest.json`, `layout.json`, `main.lua`
and optionally `style.css`, extra Lua modules and image assets.

The pack format is the GBADuo pack format (formatVersion 1 to 5); see the
repository README for the full specification.

`index.json` at the `gbduo/` level lists every published pack (id, name,
target game codes / CRC32s, region folder and path). The app downloads the
index, matches it against the running game, and downloads the pack.

A fill-in template pack is in `../template/template-pack/`.
