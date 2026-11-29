# Handwrought v0.0.5 — Category provenance

Every craft has a story.

An experimental, local-only World of Warcraft: Forever addon for artisan craftsmanship and item provenance. Interface 16001. No dependencies, no network traffic, no stat changes.

## Install (Windows)

1. Exit WoW completely. In Battle.net, select the Forever client and use the gear menu > Show in Explorer (or locate the game installation manually).
2. Find the active Forever product directory containing `Interface` and `WTF`. The product directory may differ between beta and live installations.
3. Extract the ZIP into `Interface\AddOns`. Check that `Interface\AddOns\Handwrought\Handwrought.toc` exists (not a double nested folder).
4. Launch the client, enable Handwrought in AddOns, and log in. If the interface version differs, use Load out of date AddOns for this test only and report the actual client build.
5. Run `/hw status` and `/hw report` to confirm startup. Enable Lua errors with `/console scriptErrors 1` during testing.

## Commands

- `/hw` or `/hw ledger`: current character's latest 200 recorded operations (all are stored).
- `/hw status`: version, client build, record count and relevant API availability.
- `/hw report`: copyable diagnostic report (last 300 log entries). Click the text, Ctrl+A, Ctrl+C.
- `/hw inspect`: last item hovered in the main GameTooltip. Prints item ID, GUID and matching serial; also logs them.
- `/hw inspect 0 1`: inspect first slot of backpack (bag 0, slots 1-based).
- `/hw inspect equip 16`: inspect equipped main-hand item.
- `/hw debug`: toggle detailed diagnostic logging (on by default for this alpha).
- `/hw clearlog`: clear diagnostics only, not crafting records.

## Craftsmanship v1

Recipe relative difficulty uses the documented enum: orange 0 = Apprentice; yellow 1 = Journeyman; green 2 = Artisan; grey 3 = Masterwork. Unknown difficulty remains Unknown. At base skill 300 or above, the higher of the natural rating and recipe mastery applies: 0–4 previous recorded operations = at least Journeyman; 5–19 = at least Artisan; 20+ = Masterwork. Training caps at 75/150/225 do not trigger the mastery floor. Recipe counts are per character and recipe ID, not quantities produced. The captured skill and quality do not change later. Display colors follow WoW rarity: common white, uncommon green, rare blue, epic purple. Legendary orange is reserved for a future rank.

The thresholds are provisional design defaults. All experience begins at installation, not character creation. The game-reported skill and skill modifier are recorded separately; live testing must confirm their semantics. Nothing alters actual game item quality or stats.

## First test session

Keep debug enabled and start with inexpensive materials. Do not buy costly test items.

1. Run `/hw status`. Open Blacksmithing (101) and craft one grey non-stackable item if available, then one green/yellow/orange non-stackable item. Compare profession skill, recipe color, location and the native tooltip with Handwrought's record. Note if a skill-up occurred. Hover each newly made item, then run `/hw inspect`.
2. Craft two identical non-stackable items using Create All / a quantity of two, if available. Verify two records and separate GUIDs. Move one between bag slots, then inspect it again. Cancel another cast partway through and verify there is no new record.
3. Smelt a bar using Mining (151). Craft two or three bars with Create All; check quantity vs number of operations. Mine an ore node as a negative control: no crafting record is expected.
4. Open Tailoring (65). Make a piece of equipment and a bolt of cloth, where materials and recipes permit. Stackable products should only appear in the ledger.
5. `/reload`, check ledger, hover retained gear, and inspect again. Optional: trade or mail one cheap unbound item to another of your characters on the same account, then inspect the received item. The database is shared across characters on this account but there is no peer sharing; compare GUIDs before and after.
6. Run `/hw report`, copy the text, and send it back together with observations, any screenshots of native recipe colors/tooltips, and any Lua errors. If report UI fails, `/reload` then attach `WTF\Account\<account>\SavedVariables\Handwrought.lua` (redact anything you don't want to share; it contains character names, realm, guild and item/player GUIDs). Do not send the entire WTF folder.

## Known limitations

- Version 0.0.1 was exercised on live build 71139 for blacksmithing, smelting, cancellation and reload persistence. Version 0.0.1 tooltip display was also confirmed on a Copper Bracers screenshot. Version 0.0.3 has user-reported live validation of critical tooltip and persistence tests, including same-account mail transfer. Version 0.0.4 changes tooltip placement only and requires live validation. Cross-account mail, trade and auction transfers remain unverified.
- Update by exiting WoW, backing up Handwrought SavedVariables, and replacing only the AddOns/Handwrought folder. The database schema is unchanged; previous records are retained without recalculating quality.
- A next craft announcement between success and result is deferred until the next distinct cast GUID. Overlap where the next SENT arrives before the previous result is still not proven safe.
- Only recipes with learned recipe data and an identifiable tangible output can be recorded. Mining smelting, tailoring, blacksmithing and other item-producing professions use the same generic pathway. Gathering, direct enchants, salvage and special non-item recipes are not supported in this version.
- Preferred source: `TRADE_SKILL_ITEM_CRAFTED_RESULT` matched to a pre-craft recipe snapshot. If no result is seen, a successful matching cast plus a compatible bag quantity increase may yield a clearly labeled inferred ledger entry, never an item certificate. Bulk fallback can miss casts if events overlap; incoming items during a cast can also confuse bag-based inference.
- Exact item tooltips require a non-stackable, single-unit result and an item GUID exposed both by the crafting event and the tooltip. No item-ID-only matching. Missing/ambiguous identity is ledger-only. Stackable provenance is batch/operation history, not individual stack identity.
- Cross-account sharing, mail/AH/trade continuity, ownership chains, maker profiles, commissions, and manual dedications are not implemented. Same-account continuity depends on GUID persistence and tooltip access.
- Ledger is a basic text panel, not the final visual interface. Dates display in the viewer’s local time by default. Exact UTC timestamps remain in records and debug logs. `/hw time auto` follows the WoW 12/24-hour clock preference where available, with game locale fallback; `/hw time 12`, `/hw time 24`, and `/hw time utc` override it. Dates use locale-dependent layout (English month abbreviations for enUS/enGB, numeric elsewhere); this is not complete localization. Debug logs are bounded; records themselves are not pruned in this alpha.
- The addon uses local SavedVariables. Deleting `Handwrought.lua` in SavedVariables erases history. Back up after exiting WoW before updates. No telemetry is sent anywhere.

## Development references

Public client UI API documentation (Forever branch):
- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUIDocumentation.lua
- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUITypesDocumentation.lua
- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua
- https://github.com/Thunderz96/forever-addon-kit

All Lua files were syntax checked and the core flow was exercised with mock API data; these checks do not establish real client compatibility.

### Names and legacy records
New crafts preserve the complete native Forever character name at creation. Old records lack a surname snapshot: when the original character logs in, a separate current name observation is cached by player GUID and matching first name for display. Historical records are not rewritten. An older record may show a later surname if the character has changed it. Unobserved characters retain their stored first name.

### v0.0.4 tooltip placement

The addon inserts craftsmanship details immediately below a matching native maker line using the localized ITEM_CREATED_BY string. If the line is missing or differs from the recorded maker, the original appended layout preserves explicit maker attribution. No native or other addon lines are rewritten.


### v0.0.5 category production numbers

- The hover tooltip no longer shows profession skill or a recipe-specific work number. Skill, recipe number and quality inputs remain in the ledger and SavedVariables.
- Capture the native `GetRecipeInfo(recipeID).categoryID` and `GetCategoryInfo(categoryID).name` before crafting. The stable counter key is character GUID + profession ID + category ID, not translated name. The label is captured in the crafter's client language. Each successfully recorded operation increments the category counter once, even when multiple units are produced. Quality mastery still uses exact-recipe experience at skill 300.
- The category number is fixed at creation. If the API returns no usable category ID or profession ID, no category number is assigned. If the ID is known but the name is unavailable, the count is retained and the tooltip omits the unnamed category.
- v0.0.1–0.0.4 records have no original category snapshot and are not retrospectively assigned one. Their quality, identity, skill and recipe numbers are preserved; their tooltips omit the category line. Category counts start with v0.0.5; profession and exact recipe totals include older records. No SavedVariables schema bump.
- `/hw ledger` includes category totals and profession totals for the current character; `/hw inspect` logs category ID/name, category number and recipe number; `/hw report` includes category API availability and category snapshot/commit diagnostics. The inline placement from v0.0.4 remains experimental until tested live.
- Live QA: craft two different recipes within the same category (e.g. Copper Bracers and Runed Copper Bracers) and a third in another category. Expect category numbers 1, 2 and 1, respectively, assuming no earlier v0.0.5 crafts in those categories. Check that both individual recipe counts and original skill values remain in the ledger. Interrupt a craft, reload, and make another piece in the first category: expect 3. Inspect a legacy item: no skill or category number, but original quality, location and date. Confirm the inline tooltip ordering and third-party price lines. Send `/hw report` and screenshots. Cross-account networking is not included in this build.
