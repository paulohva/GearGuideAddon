# Contributing to Well Geared

Thanks for helping out! Bug reports, ideas and pull requests are all welcome.

## Reporting a bug

Open an issue and include:

- what you did, what you expected, and what happened instead;
- your character's class, level, spec and professions;
- the full Lua error text, if there was one ([BugSack](https://www.curseforge.com/wow/addons/bugsack) makes this easy).

## Development setup

1. Clone the repository anywhere you like.
2. Link the folder into the game, so `/reload` picks up your changes. From a Command Prompt:

   ```bat
   mklink /J "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\WellGeared" "C:\path\to\your\clone"
   ```

   The link must be called `WellGeared` (the addon's name), whatever your clone's folder is called.

   On macOS, use `ln -s` into `/Applications/World of Warcraft/_forever_/Interface/AddOns/`.

3. Log in, make changes, and type `/reload`. A working copy shows "Well Geared dev" as its version.

## Code layout

| File | Purpose |
|---|---|
| `Locale.lua` | Portuguese and English: `ns.T(pt, en)` in code, `ns.P(pt, en)` pairs in the data |
| `Data.lua` | Hand-written data: places, specs (stat weights, hit and Defense caps), enchants, consumables |
| `Items.lua` | **Generated**: the items of every spec's lists, with where to get them |
| `Leveling.lua` | Hand-written: items for the way up, reputation and PvP items |
| `Recipes.lua` | **Generated**: skill, recipe and reagents of crafted items and enchants, enchant scrolls |
| `Core.lua` | Reads the character (class, level, talents, worn items, bags, bank) and the stats of any item |
| `Score.lua` | How good an item is for the spec, swaps, upgrades, enchants, consumables, professions |
| `Prices.lua` | Auctionator prices |
| `CharTables.lua` | **Generated**: tier pieces, reputations, Legacy and exploration achievements for the Score tab |
| `CharData.lua` | Hand-written: what counts in the score and for how much |
| `CharScan.lua` | Reads what the score needs and keeps it per character |
| `CharPoints.lua`, `CharTab.lua` | The points, and the Score tab |
| `UI.lua` | The window, its tabs, the minimap button and the `/wellgeared` commands |

The generated files are rebuilt by scripts kept outside this repository; change them by hand only for a
quick fix.

## Guidelines

- **Indentation:** use tabs in Lua, matching the existing code.
- **Data:** only about WoW: Forever, never retail or generic Classic.
- **Text:** short and direct, in both Portuguese and English.
- **One change per pull request**, with a short description of what it does and how you tested it
  in game.
- **Changelog:** add a line under *Unreleased* in `CHANGELOG.md`.

## Releasing (maintainers)

1. In the release pull request, move the *Unreleased* changelog entries under a new `## X.Y.Z` heading
   and set `## Version: X.Y.Z` in `WellGeared.toc` (the window title shows it; the release stops if
   the two differ).
2. Merging it runs `.github/workflows/release.yml`: it builds `WellGeared-vX.Y.Z.zip`
   (without the files listed under `ignore` in `.pkgmeta`), creates the GitHub release `vX.Y.Z` and uploads the zip to CurseForge (the
   project in the `.toc`'s `X-Curse-Project-ID`, with the repository's secret `CF_API_KEY`).

By contributing, you agree that your contributions are licensed under the project's
[MIT License](LICENSE).
