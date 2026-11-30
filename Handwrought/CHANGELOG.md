## 0.0.7-alpha.1 — Inventory diagnostics

- Add opt-in, bounded, session-only inventory snapshots, slot diffs and event logging.
- Observe visible character-bank tabs separately; no lineage assignment or crafting database changes.
- Add mock inventory cases; live validation pending.

## 0.0.6 — Foundations of Mastery

- Add material-specific native category counters, material registry, and conservative schematic-based classification.
- Capture versioned recipe reagent requirements and explicit untracked lineage state.
- Add transferable material-category mastery at 300 and curated Legendary Sulfuron Hammer recipe override.
- Show material category in minimal tooltip; retain full skill and requirements in ledger and diagnostics.
- Keep database schema and legacy records intact. No retroactive material counts or quality changes.
- Extend mock regression coverage. Live validation pending.

# Changelog

## 0.0.5 — Category provenance

- Hide profession skill and individual recipe number from item tooltips; retain both in records and ledger.
- Capture native recipe category ID/name; assign immutable category production numbers per character and profession.
- Add profession/category totals to the text ledger and category fields to diagnostics.
- Preserve exact-recipe mastery calculations and all legacy data. Older records omit category numbering rather than guessing.
- Regression tests cover cross-recipe, category, profession and character separation, missing API data, reload persistence, interrupted casts, multi-output operations, legacy tooltips and inline placement. Live validation pending.

## 0.0.4 — Inline craftsmanship tooltip

- Insert details immediately after the matching native maker attribution using tooltip line callbacks.
- Omit duplicate maker text in inline mode. If no matching maker line is available, append details with the recorded maker as a fallback.
- No changes to crafting, timestamp handling, or SavedVariables schema.
- Mock tests cover line placement, localization, missing and mismatched attribution, unknown items, and repeated rendering. Live validation pending.

## 0.0.3 — Tooltip refinement

- Remove tooltip branding, tagline and local-provenance footer; shorten production number label.
- Use standard WoW rarity colors for craftsmanship; reserve legendary orange.
- Capture full Forever character names; display GUID-bound current name for matching legacy records without rewriting them.
- Display viewer-local dates and minute-level time; preserve exact UTC timestamps and diagnostic seconds. Add `/hw time auto|12|24|utc`.
- Extend mock tests for name capture, legacy fallback, tooltip contents, palette and local time. SavedVariables schema remains 1.

## 0.0.2 — Live-event ordering hotfix

- Preserve the successful cast snapshot when Forever announces the next craft before delivering the previous result.
- Preserve the snapshot across delayed SENT/START events sharing a cast GUID.
- Omit empty realm suffixes in tooltips and label unavailable realm in diagnostics.
- Add regression tests for build 71139 event ordering, including changing skill/difficulty and repeated stack GUIDs with operation ID zero.
- SavedVariables schema unchanged; existing records retained.

## 0.0.1 — Foundations (experimental)

- Local per-character recipe counts and account-wide provenance records.
- Pre-craft profession/recipe snapshots, date, zone/subzone, maker, guild.
- Four craftsmanship ranks with provisional experience floors at skill 300.
- Exact GUID-only provenance for eligible single, non-stackable results.
- Ledger-only records for stackable items and inferred cast/bag results.
- Modern item tooltip callback and diagnostics, with guarded event registration.
- Basic copyable ledger/report UI and inspection commands.
- Offline syntax and mock-event checks; live validation pending.
