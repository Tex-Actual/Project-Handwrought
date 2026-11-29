# Handwrought — development instructions

Handwrought is a World of Warcraft: Forever addon celebrating artisans and their suppliers through factual craftsmanship and material provenance. It is not a gameplay optimization or adventuring-history addon.

## Read before changing code

- [Design](docs/DESIGN.md): product intent and UI requirements.
- [Architecture](docs/ARCHITECTURE.md): current implementation, certificate schema and proposed lineage/networking boundaries.
- [Roadmap](docs/ROADMAP.md): release sequencing and acceptance gates.
- [Decisions](docs/DECISIONS.md): agreed constraints and rationale.
- [QA](docs/QA.md): evidence, regression procedures and outstanding tests.
- [Addon README](Handwrought/README.md#v006--foundations-of-mastery), [changelog](Handwrought/CHANGELOG.md), and [mock tests](tests/mock.lua).

Baseline: v0.0.6, interface 16001; six critical live QA gates passed (owner-reported 2026-11-29); additional edge cases remain open. Verify current branch and code rather than assuming these notes are newer than the source. Lua 5.1 compatibility is required. Use Forever's actual API and treat missing, restricted or secret values as unavailable.

## Non-negotiable rules

- No stat changes, gameplay advantages, paid features, required external accounts, telemetry or combat/renown tracking.
- Preserve original creation-time quality, maker, timestamp, numbering and classification. Never invent historical data or silently rewrite old certificates. Version changes to data/rules; test migrations and reject unsupported schemas safely.
- Prefer exact item GUID plus matching item ID; never infer a physical item's certificate from an item link, name, maker or type alone.
- Separate recipe requirements from actual observed consumption; distinguish known, mixed, unknown, declared and remotely reported lineage. Never assert precise supplier quantities after stacks mix.
- Keep hover UI native-looking: details immediately after matching native maker line; no duplicate attribution, headline, tagline, skill, reagents or supplier list. Retain fallback maker attribution when required. Use WoW quality colors and viewer-local minute-level time. No native tooltip rewrites.
- No automatic historical backfill, arbitrary Legendary promotion, or ranking players by production volume. Legendary is a curated recipe/output exception.
- Keep gathering/supplier recognition opt-in when sharing becomes available. Do not publish live character names, GUIDs, logs, SavedVariables or private account data. Use synthetic fixtures.
- Keep implementation modular, defensive and dependency-light. Avoid unnecessary event traffic, unbounded network queues or intrusive notices. Do not bypass client restrictions.

## Workflow

1. Inspect the working tree, current branch and tests. Do not overwrite unrelated user changes.
2. Work on a feature/fix branch; document the goal and acceptance criteria. Make the smallest coherent change; add deterministic regression cases.
3. Run Lua 5.1 syntax checks and `lua5.1 tests/mock.lua` from repository root (or `lua tests/mock.lua` if verified 5.1). CI tests UTC, America/Chicago and Asia/Tokyo. Report actual commands/results and missing tools; mock success is not live QA.
4. Update documentation and changelog for behavior/schema changes. Do not change the version/tag merely to experiment.
5. Show diff, remaining risks and live QA steps. Do not merge, publish, push, tag, deploy into WoW, or delete/modify SavedVariables without explicit authorization. A deploy script, if added later, must use an explicit validated destination and copy only the addon.
6. Use reviewed PRs and preserve release tags. Build installable archives containing only the Handwrought folder; development files stay outside AddOns.

First Codex session: inspect source and history, run available tests, report findings and v0.0.7 readiness without editing production code. A subsequent approved task may implement material lineage. There is no automatic access to earlier chat context; use these documents and ask the project owner about unresolved product decisions.
