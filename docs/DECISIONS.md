# Design and architectural decisions

Accepted design direction as of 2026-11-29, recorded from project discussions. Implementation status is separate from intent; see ARCHITECTURE and QA. Use new dated entries to supersede decisions rather than silently replacing them.

| ID | Decision | Reason / implication |
|---|---|---|
| D01 | Name Handwrought; artisan and supplier focus | Distinctive identity; no adventuring tracker or gameplay bonuses. |
| D02 | Native recipe difficulty drives craftsmanship, independent of item rarity | Common goods can be masterworks; quality fixed at creation. |
| D03 | Max-skill mastery v2 uses exact recipe plus compatible material-category experience | Reward transferable expertise without cheap unrelated grinding. Thresholds provisional and versioned; no retroactive promotion. |
| D04 | Legendary is a curated exceptional recipe/output override | Recognize extraordinary creation, not rarity, chance, renown or volume. Only Sulfuron Hammer initially. |
| D05 | Use native category plus material family for visible ordinal | Meaningful specialization (Copper Mail Bracers vs Bronze Mail Bracers). Preserve exact recipe and profession counts behind the scenes. |
| D06 | Count operations, not produced units | One successful cast is one work; quantities separately recorded. |
| D07 | Prefer exact GUID + item ID; refuse ambiguous instance attribution | Accuracy over coverage. Stackables currently ledger-only; collision suppresses lookup. |
| D08 | Freeze original certificates; version rules, never reconstruct unsupported history | Respect provenance and older data. Legacy name lookup separate from creation snapshot. |
| D09 | Minimal hover UI, native maker-line anchor and native palette | No duplicated attribution, branding, skill, reagent or supplier clutter. Fall back when maker match unavailable. |
| D10 | UTC epoch stored, viewer-local minute display | Timezone from computer's local time, not locale or location lookup; locale for date layout and clock preference. |
| D11 | Requirements are distinct from consumed inventory and contributor evidence | Schematic data cannot prove sourcing. |
| D12 | Merge contributor sets, not per-unit claims | Jason 17 + John 3 gives mixed source stock associated with both; splits inherit mixed ancestry. No exact physical contribution claim after merge. |
| D13 | Keep supplier roles and immutable lineage snapshots | Gatherer, smelter, supplier, final artisan distinct; later merges cannot rewrite finished works. Use GUID identity, not display names. Unknown stock remains unknown. |
| D14 | Supplier recognition belongs in ledger details, not hover | Supports community without clutter; remote recognition requires opt-in sharing. |
| D15 | Separate local creation records and future peer cache; no mandatory backend | Request/cache peer data where client permits; offline availability and conflicts need testing; no claim of server authentication. |
| D16 | Reject item renown and combat/adventure history | Soulbound sentimentality is interesting but outside original artisan purpose. Legendary remains a creation distinction. |
| D17 | GitHub as source of truth, MIT license, reviewed PRs | Keep source/tests/version history and design context together; no private live data in public repository. |
| D18 | Test cheap recipes first; no costly max-skill or Legendary craft required for early QA | Mock tests cover thresholds; live tests validate actual APIs and cheap inventory operations. |

## Open questions

- Does a physical item GUID survive independent-account trade, mail and auction? Is it exposed in every tooltip context?
- Which inventory events and snapshots reliably identify merges, splits, automatic stacking and consumed slots? How do banks, bags and mail affect visibility?
- How should gathering roles be observed when one action loots multiple items or old and new stock mix? When evidence is ambiguous, default to unknown.
- How should certificate and lineage IDs survive database reset/restore, and how should conflicting peer claims be stored or rejected?
- What data and consent model should peer sharing use? Which supported channels can address Forever full names?
- Which new Forever materials/exception recipes need registry changes? Which other exceptional recipes qualify as Legendary? Require review, not automatic rarity/cost rules.
- Can the Sulfuron Hammer → Sulfuras transformation be correlated safely without losing original attribution?
- Are profession skill, modifier and cap semantics reliable at 300 on the live client? Thresholds are tunable for future certificates only.
- Should expanded Shift-hover details, additional verbs and workshop metadata be implemented after core ledger? No decision to add them now.

No decisions here authorize changing main, deploying into the client's AddOns directory, publishing player data, or silently implementing future scope.
