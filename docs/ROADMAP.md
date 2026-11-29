# Roadmap and release gates

Status as of 2026-11-29. The roadmap is a plan, not a release promise. Keep small independent PRs and test on the target client.

| Version | Focus | Status |
|---|---|---|
| 0.0.1 | Craft tracking and local provenance | Live baseline validated in part |
| 0.0.2 | Bulk craft event-order hotfix | Offline regression; live overlap remains open |
| 0.0.3 | Full names, local time, minimal rarity-colored tooltip | Critical QA user-reported pass; same-account mail pass |
| 0.0.4 | Inline maker-line details | Implemented, live confirmation pending |
| 0.0.5 | Native category counters, hide skill on hover | Implemented, live confirmation pending |
| 0.0.6 | Material categories, mastery v2, reagent requirements, versioned certificates, Legendary registry | Implemented; live QA in progress |
| 0.0.7 | Inventory and stack lineage | Next planned |
| 0.0.8 | Cross-account certificates and lineage sharing | Planned |
| 0.1.0 | Artisan's Ledger | Planned |
| 0.2.0 | Supplier's Ledger, artisan profiles | Planned |
| 0.3.0 | Commissions, inscriptions, workshops | Planned |
| 1.0.0 | Public release | No date set |

## Gates

**0.0.6:** confirm actual craft results, material grouping, isolation by character/profession/category/material, inline tooltip placement, date and attribution, interruption and persistence, legacy history. Inspect diagnostic evidence. Fix blockers before building lineage.

**0.0.7:** start with a diagnostic-only inventory experiment; map merge/split/move/consume behavior in live Forever. Establish which evidence can tie consumed inputs to stock. Then implement local immutable lineage and unknown/mixed ancestry semantics with regression coverage. Validate same-account inventory operations without networking. Gathering/loot recognition can be staged if APIs require separate investigation. Do not promise exact contributors for mixed subsets. Keep suppliers off hover UI. No need to build the full Supplier's Ledger now.

**0.0.8:** validate addon messaging, identity and serialization with second tester. Support exact-GUID certificate request/cache if GUID survives; otherwise test deterministic transfer mapping or omit uncertain matches. Test independently direct trade, cross-account mail, auction (including offline seller limitations), repeated messages, conflicts, opt-out, and unknown/partial data. No automatic global broadcasts or trust claims. Preserve local history/counters.

**0.1.0:** native movable, searchable ledger; filters, per-character/account scope, recipe and material details, creation facts and lineage when available, no unnecessary statistics or performance regression. Verify large histories and old data.

**0.2.0 onward:** contributor-linked works, role distinctions and profile/workshop options; explicit community consent and reported-vs-observed facts. Commissions and dedications are optional roleplay, not mandatory marketplace features. Public release requires stable data migration, live multi-account tests, privacy and documentation review, packaging and maintainable support process.

Renown and combat/adventuring history are explicitly out of scope. No planned 0.4/0.5 renown releases. Keep future possibilities separate from accepted scope.

## Release workflow

Use main as reviewed baseline, feature/fix branches, PRs, mock tests and live QA evidence. Preserve tags v0.0.1 through v0.0.6; these are reconstructed source snapshots. Later tag only reviewed releases; use GitHub pre-release artifacts for testers, and CurseForge when ready. GitHub Actions auto-packaging and CurseForge publishing are future improvements, not currently configured. Do not publish credentials or private QA data.
