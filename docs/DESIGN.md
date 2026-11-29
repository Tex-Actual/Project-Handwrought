# Product design

## Purpose

Every craft has a story. Handwrought makes the maker, workmanship, origin, and collective effort behind crafted goods meaningful in a player-driven community. An ordinary copper item may be a masterwork, while an epic item may be a novice's work. The addon does not change actual item rarity, damage, armor or attributes. Players without it need not change how they play.

The project owner wants all crafting professions supported, with suppliers included over time. The initial testing environment is Windows, Forever 1.60.1 build 71139/interface 16001, with blacksmithing, mining and tailoring available and a second independent account tester willing to help. These are historical QA conditions, not requirements for every player.

## Hover experience

The native maker attribution is the anchor. Insert only the additional details directly beneath it, before vendor or auction data where supported:

    <Made by Example Ironhand>
    Masterwork Craftsmanship
    The Great Forge, Ironforge
    Nov 28, 2026 · 4:14 PM
    Copper Mail Bracers · No. 2

Illustrative text, not a screenshot or actual record. No Handwrought header, slogan, footer, extra maker line, numerical skill, raw reagent list or supplier list. Native stats and third-party price lines must remain intact. If native maker text cannot be reliably matched, use appended details with explicit maker attribution. Unknown data should be omitted or labeled honestly. Preserve the exact stored timestamp; render local time at minute resolution with client preference and optional UTC.

Quality colors: Apprentice common white #FFFFFF; Journeyman uncommon green #1EFF00; Artisan rare blue #0070DD; Masterwork epic purple #A335EE; Legendary orange #FF8000. Never recolor the native item name based on Handwrought quality.

## Craftsmanship

Orange/yellow/green/grey relative recipe difficulty maps to Apprentice/Journeyman/Artisan/Masterwork. Unknown stays Unknown. At base skill >=300 and no known lower training cap, the minimum is Journeyman; Artisan requires 5 prior exact-recipe operations or 3 plus 25 prior operations in the same material-category; Masterwork requires 20 or 10 plus 100 respectively. Take the higher natural and experience rank. No category-only promotion; no cross-material bonus. Skill cap semantics and racial modifiers need live verification.

Legendary is a curated exception, never a random proc, native-rarity shortcut or volume achievement. Initially only Sulfuron Hammer (recipe 21161, output 17193), an exceptional feat of resources/training/facilities. Both IDs must match. Other candidates require explicit review. Transformation into Sulfuras is not yet tracked; it must not erase the original artisan or falsely attribute the forging to the person combining the items.

## Production experience

Record four independent per-character measures: profession totals, native category, material + native category, and exact recipe. Each successful operation counts once regardless of output quantity. Exact recipe experience drives mastery; compatible material-category experience can contribute at max skill. Tooltip serial is the material-category ordinal, with native-category fallback when available. Old serials are immutable and tracking starts when the relevant version begins observing the data.

Use native IDs and stable material IDs rather than display strings. Metals, cloths and leathers have tier families; mining uses smelted output. Other professions can retain native categories. Mixed, uncertain or unsupported recipes may fall back rather than guess. The registry must be extensible for Forever recipes.

## Material lineage (planned)

Recognize gathering, refining, alloying, supplying and final crafting as distinct roles. Jason's 17 copper bars merged with John's 3 should produce source stock associated with both, displayed in details as e.g. “Smelted by Jason; John”. This does not prove any consumed subset contained contributions from both. Splits inherit mixed ancestry; later merges must not mutate older certificates. Unknown inputs remain unknown, never implicitly credited to known names.

The Artisan's Ledger shows recipe requirements, original quality inputs, production counts and, when supported, material lineage. A Supplier's Ledger will show works associated with a contributor's source stock, not exact quantities or guaranteed physical contribution when ambiguous. Remote recognition depends on opt-in record sharing. Track by character GUID and role; show full names from the relevant observation or certificate.

## Future UX

A movable native WoW journal with character/account views, filters by profession/category/material/recipe/quality, searchable works, first/latest dates, operation versus output totals, item icons and detail view. Later: workshop names, maker marks, profiles, commissions, dedications and inscriptions. Player-written claims are clearly distinct from automatic facts. No leaderboards or grind incentives. Shift-expanded details are optional/deferred, not a requirement for v0.0.7.

## Out of scope

Combat, leveling and raid histories, adventuring accomplishments, item renown and sentimental item chronicles are explicitly removed from scope. Soulbinding does not need to be circumvented. Ownership transfer is relevant only to preserve access to the original artisan's certificate; do not add a general adventure tracker. No gameplay bonuses, telemetry, mandatory central service or monetization.
