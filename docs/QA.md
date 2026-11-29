# QA and live evidence

Status: 2026-11-29. Use actual logs, screenshot observations and test dates. Distinguish mock tests, user-reported live success and independently visible diagnostic evidence. Do not copy raw live logs or identifying names/GUIDs into this public repository.

## Recorded evidence

- v0.0.1 on Forever 1.60.1 build 71139, interface 16001: 12 successful operations (8 tin smelts, 4 blacksmithing equipment pieces). Two Copper Bracers had distinct item GUIDs, same recipe/item type and different pre-craft skills 101 and 102. A stack of eight Tin Bars reused the same result GUID. Three natural quality ranks observed (Masterwork, Artisan, Journeyman); no Apprentice test recorded. Zone/subzone and UTC recorded. Interrupted craft had no result/record; records survived later sessions. A screenshot confirmed actual tooltip display.
- Bulk log sequence: SUCCEEDED → CRAFT_BEGIN → RESULT → next SENT/START. v0.0.1 replaced unrecorded context prematurely; v0.0.2 added a fix and mock regression. The log did not show changed skill during the bulk smelting test, so wrong quality was a potential issue, not a demonstrated bad record.
- v0.0.3: user reported critical QA passed, including same-account mail transfer. Report showed full surname via legacy lookup, local enUS clock vs UTC sample, same two equipment GUIDs/records across inspect events and reloads. Report still contained the original 12 records: no independently recorded fresh v0.0.3 craft. Exact mail operations not in report; transfer success is user-reported. Cross-account transfers remain untested.
- v0.0.4/0.0.5: releases implemented and mock-tested; no explicit live pass recorded in this handoff.
- v0.0.6: project owner submitted all six critical live QA gates as PASS on 2026-11-29: inline tooltips, material classification, category counters, material separation, reagent snapshots, and historical integrity. Observations were blank; no defects reported. This is user-reported evidence, not an independently inspected event trace or screenshot. Original release reported syntax/mock/archive checks passing; hosted CI and additional edge-case results are not established by this report.

## Automated tests

From repository root, with Lua 5.1 installed:

    lua5.1 tests/mock.lua

Windows may use `lua tests/mock.lua` (verify Lua 5.1). Syntax: run `luac5.1 -p <file>` on each Lua source and test file. CI .github/workflows/test.yml uses ubuntu-latest and Lua 5.1, syntax checks and mock tests in UTC, America/Chicago, Asia/Tokyo. Run on PR and main push. Record environment and actual results; mocked WoW APIs are not proof of live compatibility. Review tests/mock.lua for specific existing cases before adding new ones.

## v0.0.6 critical gate results

| Critical gate | Owner-reported result |
|---|---|
| Inline tooltips | PASS |
| Material classification | PASS |
| Category counters | PASS |
| Material separation | PASS |
| Reagent snapshots | PASS |
| Historical integrity | PASS |

All six critical gates satisfied. Proceed to v0.0.7 diagnostic planning. Do not infer individual detailed test results from these broad gates; full checklist below is retained for regression and additional evidence.

## v0.0.6 detailed regression checklist

Exit WoW, back up only Handwrought SavedVariables, replace addon folder only, enable /console scriptErrors 1, retain existing records. Use cheap materials. Verify version/build with /hw status; /hw report is bounded last 300 log entries.

- [ ] Startup and legacy database: existing quality, dates, identities, numbering unchanged; older records omit unrecorded material/category numbers.
- [ ] Hover: details immediately after matching native maker; no duplicate name, branding, skill or requirements; vendor/auction and other addon lines intact. Test missing/mismatched native maker and unknown items; equipped item and reload.
- [ ] Copper Bracers then Runed Copper Bracers: same Copper Mail Bracers material-category increments by 1 each (1,2 only if no prior crafts). Copper in another category has independent counter. Bronze in same category has independent material counter and shared native category counter.
- [ ] Inspect older and newer gear: immutable ordinals, full maker name, local minute date, correct location, standard quality colors, matching GUID/item ID.
- [ ] Mining: Create All several bars; operations vs units, separate material groups, same stack GUID may be repeated, no instance certificate for stackable goods. Mining ore is not yet tracked.
- [ ] Tailoring: linen gear and bolt, another recipe in same group if available; verify material and requirements. Check profession/character separation.
- [ ] Interrupted craft creates no record/counter increment. Bulk skill-up (if cheap) records correct pre-craft skill for each cast. Check for unmatched/duplicate results.
- [ ] /hw ledger and /hw inspect show skill, material, category, exact recipe counts and recipe requirements/status. Requirements match recipe window, not assumed actual consumed stacks.
- [ ] /hw time auto/12/24/utc; preferences persist; UTC underlying timestamp unchanged.
- [ ] /reload and full relog retain history and new counters. Same-account mail optional regression.
- [ ] /hw report, screenshots and errors gathered and redacted. Record pass/fail/untested separately.

No need to level to 300 or make a Sulfuron Hammer for this release's live QA; rely on mock tests for thresholds/override until naturally available. Do not mark live max-skill/Legendary tests passed without evidence.

## v0.0.7 experiment matrix (planned)

Use two inexpensive material stacks and initially local data. Log pre/post bag/slot, item ID, stack count and GUID, action and event order. Check merge both directions, split, partial merge, auto-stack acquisition, bag move/swap, partial and full consumption, two possible source stacks, repeated bulk craft, new output into existing stack, vendor and bank movement, mail attachment/receive, reload. Include tracked + unknown inputs and interrupted craft. Test that mixed contributor sets dedupe, split inherits ancestry, unknown remains marked, old finished certificates do not change, and ambiguous changes are not attributed. For gathering, distinguish a genuinely observed source from an existing identical item. Test cross-account contributors only once communication exists. Add mock event sequences based on live traces.

## v0.0.8 experiment matrix (planned)

Both accounts install same experimental version. Create two identical items; compare GUID before and after direct trade, mail, and AH separately. Check lookup, correct original maker/quality/date/material number, record caching across reload and original crafter offline after exchange. Test no peer/no record, mismatched item ID, malformed/oversized/duplicate/conflicting payload, opt-out, throttle, old schema, unknown lineage, mixed source contributors, and ensure local production totals never increment from received records. Remote claims are not authenticated; don't infer ownership history from availability.

## Commands and report template

/hw status; /hw ledger; /hw inspect (hover first); /hw inspect 0 1; /hw inspect equip 16; /hw report; /hw time auto|12|24|utc; /hw debug; /hw clearlog (only diagnostics). No test should erase crafting history.

Report: version/client build, scenario, expected, actual, pass/fail/untested, steps, reproducibility, relevant redacted event sequence, error text, screenshot with private details removed. Replace character/item GUIDs consistently with aliases to preserve comparisons. Never upload full WTF or personal SavedVariables publicly. If a full local file is essential, use private review and informed permission.
