# Architecture and data contract

Baseline: v0.0.6, imported source at commit 34e991df6c13a5541d1c8da3e42a07555ae21351. Current implementation is local-only. Read the code before modifying the contract.

## Current files and execution

`Handwrought/Handwrought.toc` declares interface 16001, SavedVariables HandwroughtDB, and load order Core, Craftsmanship, Materials, Identity, Crafting, Tooltip, UI. All use the shared addon namespace H. Core owns event dispatch, defensive API reads (Plain/Call/Field), database and commit, identity name observations and date formatting. Crafting captures recipe/profession/schematic context and correlates cast and result events. Craftsmanship applies quality rules. Materials snapshots requirements and classifies families. Identity reads bag/equipment GUIDs and exact lookup. Tooltip uses modern TooltipDataProcessor line/post callbacks. UI provides text ledger and diagnostics; it is not yet the planned graphical ledger. Tests mock APIs in tests/mock.lua.

## Craft event flow

- Learned item-producing recipe snapshot from TRADE_SKILL_CRAFT_BEGIN, CraftRecipe secure hook and/or matching SENT/START; collect GetRecipeInfo, GetProfessionInfoByRecipeID, GetRecipeSchematic, native category, skill, identity, output and bag context.
- Preferred result: TRADE_SKILL_ITEM_CRAFTED_RESULT with matching item ID, positive quantity and active snapshot. Filter non-item/enchant/bonus/reward cases; no record for cancelled casts.
- Build 71139 observed bulk ordering: SUCCEEDED → next CRAFT_BEGIN → previous RESULT → next distinct SENT/START. Preserve prior successful context until result. Current tracker has one active context; next distinct SENT before previous result remains a risk. Repeated stack GUID and operationID 0 are legitimate; do not deduplicate all results by either alone. Nonzero matching operation/result is deduplicated in a short window.
- After successful cast, if no result, current 0.8s fallback checks compatible output bag delta and complete snapshots; source is cast+bag (inferred). It can miss overlapping results or be confounded by incoming items. Never bind fallback to an instance GUID; consider improving it separately.
- Commit records completion timestamp and completion location with snapshot fallback; quality inputs come from pre-craft context. The existing chat notification is not a new design requirement; avoid adding spam.

## Current SavedVariables

Account-wide HandwroughtDB envelope schema=1; unsupported schema disables tracking. Fields: records keyed by serial, byGUID maps physical GUID to serial (false marks collision), artisans keyed by character GUID, serial account counter, log bounded at 300, debug, optional timeStyle. Artisan fields: counts keyed by string recipe ID, total, categoryCounts keyed professionID:categoryID, materialCounts keyed professionID:categoryID:materialID; optional observedName, observedFirstName, nameObserved. Ledger shows current character's latest 200 records, all records remain stored.

New certificate fields (optional when unavailable; see Core.Commit/Crafting.commit):
- serial / certificateID = makerGUID:account-local serial; workNumber, recipeNumber, previous; certificateSchema=2, qualityRule=2, classificationRule=1.
- makerGUID, maker (first name), makerFullName, realm (may be empty), guild.
- recipeID, recipeName, itemID, itemGUID, link, quantity, stackMax, source, snapshotSource.
- profession, professionID, parentProfessionID, professionEnum, skill, skillMax, skillModifier, difficulty, quality.
- categoryID/name/number, materialID/name/number, materialPrevious, classificationSource.
- created and started epoch seconds, zone and subzone.
- reagents array, reagentStatus, materialLineage={schema=1,status="not tracked"}.

No globally authenticated IDs yet. Local counters could collide after reset/restore or on imported data. Before network sharing design collision/conflict handling, stable namespaces and validation; do not claim cryptographic authenticity. Keep future lineage links or transfer events separate/versioned rather than rewriting immutable creation facts.

Only single-unit, non-stackable results with an eligible item GUID are indexed for tooltips. Lookup validates item ID. A collision suppresses lookup rather than replacing the earlier certificate. Same-account mail was user-tested with persistent GUID; cross-account transfer and remote tooltip data remain unverified.

Legacy records are preserved: v0.0.1–0.0.4 lack category snapshot; v0.0.5 may have category but no material snapshot. No retrospective numbers. Legacy first-name-only records may use a separately stored current name observation for matching GUID + first name; not evidence of surname at creation. New records preserve full name. GetServerTime epoch (time fallback); local date at render time, locale affects layout not timezone. Realm name can be unavailable.

## Classification

Materials.lua holds stable family strings and item IDs (including Heavy Thorium, Azerothium, Legionite) and English labels. Identify profession using parent/native skill IDs, enum or English fallback. Mining uses output metal. For blacksmithing/engineering use bars; tailoring/first aid cloth; leatherworking leathers/hides. Use required schematic slots, total recognized structural reagent quantity; suppress gold/silver accents if another metal exists. Ties, partial or ambiguous recognized alternatives fall back. Unrecognized structural inputs can still lead to misclassification; registry is not exhaustive. Overrides require recipe/output; Sulfuron Hammer is Arcanite family. Quality formula is in DESIGN.md and Craftsmanship.lua.

ReagentSnapshot stores slot quantity/required/slotIndex/dataSlotIndex/reagentType/hidden, item/currency options, variable quantities, and status schematic/partial/unavailable. These are requirements, not consumed stacks. Quantity of a recipe slot is not proof of supplier or selection. Do not use them alone as lineage evidence.

## v0.0.7 proposed architecture — not implemented

First instrument before designing a permanent tracker. Observe bag snapshots (bag/slot, item ID, count, GUID) and event timing for moves, merges, splits, auto-stacking, crafting consumption, acquisition, bank, vendor and mail. Use guarded native hooks/events only, no protected action automation. Verify stable GUIDs and what changes on merges/splits; current tests only prove one repeated smelting stack GUID. Capture pre/post deltas with cast/transaction correlation; ambiguous deltas must stay unresolved.

A possible model: separate immutable lineage nodes keyed by local IDs, inventory stack associations (item GUID + validated item ID; slot is transient), contributor identities (GUID, observed name, role), parent refs, evidence type, unknown/partial/mixed status. Union contributor identities on observed merge; inherit ancestry on split. On craft, capture source lineage snapshot (or immutable refs) for demonstrably consumed inputs. If multiple indistinguishable stacks could supply the recipe, mark candidate stock association/uncertain rather than confirmed consumption. Unknown stock stays explicitly unknown; do not copy names from an unrelated equal item ID. Avoid unbounded recursive expansion, dedupe refs, handle cycles, and consider history growth and migrations. Do not delete history if a stack merely leaves visible inventory. Exact field names, storage layout and event coverage require live experiments and review before implementation.

For future remote sharing (v0.0.8), use native addon messaging within supported channels; test routing with full Forever names and two accounts. Prefer request/response and caching over indiscriminate broadcast. Validate schema, sizes, types, identifiers, item ID, source, duplicate/conflicting payloads; throttle, bound memory and timeout; never execute received Lua. Remote data are claims, not server-authenticated. Keep local creation records distinct from imported cache and avoid incrementing local production counters for remote certificates. Allow opt-in sharing and no external account. Unknown when no peer/cache can supply a record, including offline seller or auction delivery. Test direct trade, cross-account mail and AH separately. No network protocol has been implemented or approved yet.

## References and risks

See [addon README](../Handwrought/README.md#v006--foundations-of-mastery) for original Forever UI API and community data links. Prefer live client evidence over general Retail/Classic assumptions. Do not persist restricted/secret API values; guard calls and field access. Review race conditions, optional IDs, legacy schema, GUID collisions, material ambiguity, long-term storage, duplicate imports and third-party tooltip callbacks. Full translation, gathering, direct enchantments, actual reagent attribution, cross-player sharing, transformation and full graphical ledger are not yet implemented.
