# Handwrought

*Every craft has a story.*

An experimental World of Warcraft: Forever addon for craftsmanship and item provenance, centered on the artisans and suppliers who create items. No gameplay bonuses, telemetry or external dependencies. The latest imported release is **v0.0.6**; all six critical live QA gates passed (owner-reported); further edge cases remain open.

## Installation and development

- Copy the `Handwrought/` directory into the game's `Interface/AddOns/` directory (keep the folder name exactly `Handwrought`). Do not copy the repository root or `tests/` into AddOns.
- Keep and back up SavedVariables outside this repository.
- See [addon documentation](Handwrought/README.md#v006--foundations-of-mastery) and the [changelog](Handwrought/CHANGELOG.md).
- From the repository root, run `lua5.1 tests/mock.lua` with Lua 5.1 installed (or use `lua tests/mock.lua` if the executable is named `lua`). The tests mock WoW APIs; they do not replace in-game testing.

## Workflow

- `main`: reviewed code; alpha builds may still require in-game validation.
- Use a feature/fix branch and open a pull request for each change.
- Tag releases `vX.Y.Z` and attach an installable ZIP containing only `Handwrought/` to the matching GitHub Release. Mark experimental releases as pre-releases.
- Report bugs through Issues with addon version, client build, reproduction steps, expected/actual behavior and redacted diagnostics. Do not publish unredacted SavedVariables or player GUIDs.

## Roadmap

- v0.0.6: material groups, mastery and Legendary recipe registry; critical live QA passed.
- v0.0.7: stack and material lineage tracking.
- v0.0.8: cross-account certificate and lineage sharing.
- v0.1.0: Artisan's Ledger.
- v0.2.0: Supplier's Ledger and artisan profiles.
- Later: commissions, inscriptions and workshop identities.

Combat, adventuring history and item renown are out of scope. Never retroactively invent crafting history or claim precise material sourcing from mixed stacks.

## History and license

Tags v0.0.1 through v0.0.6 are exact source snapshots reconstructed from the original developer ZIP archives. Git commit dates and author label reflect this import, not original development dates or authorship. The addon is licensed under [MIT](Handwrought/LICENSE).
