# Changelog

All notable changes to **KR CoreOS** are documented here.
This project targets Project Zomboid **Build 41** and **Build 42**.

## [1.3.1] — Temporary loot override for the KR mods

Since 1.3.0 the KR mods (SolarOS, Fuel, Lights, FriOS, FriOS Bags, FriOS Ice, TakOS and
TakOS Ruck) spawned far too often: each item had its chance in a hundred or more container
types, and many of their items share the same containers. Until each of those mods ships its
own loot settings, CoreOS sets their chances.

### Changed
- **KR items spawn at fixed chances per container.** Each item keeps the places its mod
  gives it: **4%** in its main places, **2%** in the secondary ones and **1.5%** in the least
  likely ones. Late-game items: **3%**, **1.5%** and **1%**.
- Items from any other mod that uses CoreOS are not affected.
- Loot already generated in a save does not change; containers not yet filled use the new
  chances.
- Build 42 only.

## [1.3.0] — Probabilities are real percentages

`prob` in `KRCore.dist.add` now means what the documentation always said: the chance that
one container of that group holds the item. `0.30` = 30%.

### Fixed
- **Item probabilities were raw game weights, not percentages.** CoreOS inserted `prob`
  straight into `ProceduralDistributions`, where the game reads it as a weight per roll
  (`weight × 100 × lootSetting` out of 10,000). With the default loot settings, `0.30`
  meant about **0.7%** per container instead of 30%, so items from every mod using CoreOS
  were around 40 times rarer than intended.

### Changed
- **`prob` is converted into the game's weight for each container**, using that container's
  `rolls` and the default B42 loot setting (0.6). The chance per container is the same in
  every container of the group, whatever its rolls.
- Server loot settings and the zombie-density bonus still apply on top, like any vanilla item.
- `prob` of 1 or more is capped at 99%.
- New public helper `KRCore.weightFor(prob, rolls)`.
- Build 42 only: the Build 41 version is unchanged.

**For mod authors:** your existing calls need no edits, but every item will spawn far more
often than before (now as often as your numbers say). Review your values: a group with many
containers, such as `INDUSTRIAL`, at `0.30` puts the item in about one of every three of
those shelves.

## [1.2.3] — Vehicle zone groups

Brings the vehicle side up to par with items: **semantic groups, combos, `custom`
overrides, dedupe and validation** — instead of raw `VehicleZoneDistribution` names.

### Added
- **`KRCore.VZONE` — vehicle zone groups** (the vehicle equivalent of `KRCore.LOC`):
  friendly names that expand to real zones — `RESIDENTIAL`, `PARKING`, `POOR`, `RICH`,
  `DEALERSHIP`, `TRAFFIC`, `JUNKYARD`, `COMMERCIAL`, `FARM`, `AIRPORT`, `POLICE`, `PRISON`,
  `FIRE`, `AMBULANCE`, `RANGER`, `SERVICES`, `ADVERTISING`, `STORY`.
- **`KRCore.VCOMBO` — vehicle combos** (recursive union, deduped): `CIVILIAN`, `WRECKS`,
  `EMERGENCY`, `WORK`, `URBAN`, `ANYWHERE`.
- **`custom` for vehicles** — `custom = { { name = "junkyard", chance = 5, index = -1 }, ... }`,
  applied before groups (first write wins), mirroring the item `custom` key.
- New taxonomy file `42/media/lua/server/KRCore_LocationsVehicles.lua`, plus
  **[GROUPS_VEHICLES.md](GROUPS_VEHICLES.md)** (every group → zones) and
  **[docs/EXAMPLE_Vehicles.md](docs/EXAMPLE_Vehicles.md)** (how-to guide).

### Changed
- **`KRCore.dist.addVehicle` now resolves names** as group → combo → raw zone (recursive,
  cycle-guarded). Raw zone names still work unchanged, so existing calls need no edits.
- **Dedupe by vehicle table, not by name.** Several PZ zones alias one table
  (`trafficjamn/s/e/w` share it; `business2..business12` too), so a vehicle is written once
  even when a group touches several aliases — no redundant entries. As a result a group like
  `TRAFFIC` correctly covers *all four* jam directions with a single write.

### Notes (PZ internals surfaced by this work)
- The four traffic-jam zones share one vehicle table → registering in one covers all directions.
- The 3Network van zone is `network3` (not `network`).
- `trades / delivery / professional / middleClass / struggling / evacuee / racecar` are used
  only by randomized vehicle *stories*, not regular map spawning (grouped as `STORY`).

> **Backward compatibility:** existing `addVehicle` calls with raw zone names are unchanged.
>
> **B41:** the vehicle group taxonomy targets B42 zones; B41 keeps the raw-name API (still works).

## [1.2.2] — Vehicle distribution API

### Added
- **`KRCore.dist.addVehicle(vehicleID, zones)`** — documented. Registers a vehicle in
  `VehicleZoneDistribution` so it spawns in the world; `zones` maps a zone name to its
  `spawnChance`. Processed on `OnInitWorld`. Dependent mods no longer touch
  `VehicleZoneDistribution` directly — e.g. KR FriOS Simplified (B41) now delegates its
  KRFStepVan spawn to this API instead of its own file.

### Fixed
- Corrected the vehicle-zone names in the API docs: removed the non-existent `farm`
  zone and added `parkingstall` / `trailerpark`. Any zone present in
  `VehicleZoneDistribution` works; unknown ones are skipped with a warning.

## [1.2.1] — Fine-grained taxonomy & combo overhaul

### Added
- **140 location groups.** The coarse groups from 1.2.0 were split into fine,
  curated, **non-overlapping** groups so items land where they thematically belong.
  Each of the **1418** B42.20 containers now belongs to exactly one group. New families:
  - `ELECTRONIC_*` · `MECHANIC_*` · `MEDICAL_*` · `INDUSTRIAL_*`
  - `BOOKS_*` (FICTION / SCIFI / NONFICTION / HOBBIES / COMICS / NEWS / CHILDS / GENERAL / ELECTRONIC / MECHANIC / MEDICAL)
  - `GROCERY_*` (PRODUCE / MEAT / BAKERY / SNACKS / PANTRY / BBQ / DRINKS / PREPARED / TOBACCO)
  - `CLOTHING_*` · `OFFICE_*` · `HYGIENE_*` · `KITCHEN_*` · `SPORTS_*` · `MEDIA_*` · `FURNITURE_*` · `FRIDGE_*` · `FREEZER_*`
  - `GUNFIRE_*` — firearms by source (store / military / police / SWAT / prison / ranger / criminal / generic)
  - New standalone groups: `SAFEHOUSE_GEAR`, `LOCKERS`, `STASH`, `RESTAURANT`, `SPA`
- **`CRATES_*` — a warehouse family (18 groups).** Every storage crate in the game, split
  by content (CANFOOD, FOOD, DRINKS, LIQUOR, KITCHEN, APPLIANCES, ELECTRONIC, TOOLS, METAL,
  MATERIALS, FURNITURE, CLOTHING, FARMING, MEDIA, BOOKS, SPORTS, MISC, TRASH). Crates are a
  distinct high-yield loot context, so they form their own axis.
- **`SPIFFO`** — a brand group gathering every Spiffo's loot table in one place,
  independent of physical context.
- **Recursive combo resolver** — a combo may now reference other combos (cycle-guarded),
  enabling layered groupings.
- **30 combined groups (`KRCore.COMBO`)** in two layers:
  - **Roll-ups** rebuild each old coarse name as the union of its fine groups, so existing
    registrations keep working: `ELECTRONIC`, `MEDICAL`, `INDUSTRIAL`, `BOOKS`, `CLOTHING`,
    `GROCERY`, `GUNFIRE`/`FIREARMS`, `OFFICE`, `HYGIENE`, `KITCHEN`, `SPORTS`, `MEDIA`,
    `FURNITURE`, `FRIDGE`, `FREEZER`, `SURVIVAL`, `SPECIAL`, `CRATES`, `AUTOMOTIVE`.
  - **Concepts**: `WAREHOUSE`, `POWER`, `COLD_STORAGE`, `COOKING`, `FOOD`, `MILITARY`,
    `TACTICAL`, `WARZONE`, `LAW`, `WORKSHOP`.

### Changed
- Groups are now **single-membership** — no container lives in two groups; combos
  add breadth on top with automatic dedupe.
- Source comments rewritten in English.

> **Backward compatibility:** the old coarse group names still resolve — they are now
> combos that expand to the matching fine groups — so mods written against 1.2.0 need no
> changes.

> **B41:** unchanged.

## [1.2.0] — B42.20 support & full container coverage

### Added
- **Full B42.20 loot coverage** — every one of the **1418** `ProceduralDistributions`
  containers in Build 42.20 is now assigned to a group, so KRCore works as a
  general-purpose distribution API, not only for the KR mods. See [GROUPS.md](GROUPS.md).
- **22 new location groups**: `CLOTHING`, `FIREARMS`, `WEAPONS`, `AMMO`, `BOOKS`,
  `MEDIA`, `OFFICE`, `SPORTS`, `TOYS`, `HOBBY`, `JEWELRY`, `FARMING`, `PET`,
  `MATERIALS`, `HYGIENE`, `TRASH`, `LIQUOR`, `FURNITURE`, `SCHOOL`, `SCIENCE`,
  `RELIGION`, `GROCERY`, plus an `OTHER` catch-all for generic containers.
- **New combos**: `WARZONE` (MILITARY + FIREARMS + WEAPONS + AMMO),
  `FOOD` (GROCERY + FRIDGE + FREEZER), `WORKSHOP` (INDUSTRIAL + MECHANIC + MATERIALS).
- **`tools/generate_groups.py`** — regenerates the group file and `GROUPS.md` from
  any `ProceduralDistributions.lua`, preserving existing membership. Re-run it on
  future builds to pick up new containers (`python tools/generate_groups.py --write`).

### Changed
- The 18 original groups were expanded with the new B42.20 containers matching their
  theme (the new prison, logging compound, factories, etc.). **Existing members are
  preserved.**
- Container names re-verified against **B42.20**.

> **B41:** this expansion is B42-only. The B41 group set is unchanged; the new groups
> are not defined on B41 (targeting them there logs a harmless "unknown group" warning).

## [1.1.0] — Location groups & combined groups

### Added
- **Combined groups (`KRCore.COMBO`)** — a single name that expands to the
  deduplicated union of several `KRCore.LOC` groups, used exactly like a normal
  group in `KRCore.dist.add()`:
  - `POWER` = `ELECTRONIC` + `MECHANIC` — energy, batteries, appliances
  - `TACTICAL` = `MILITARY` + `SURVIVAL` — field gear
  - `COLD_STORAGE` = `FRIDGE` + `FREEZER` — all cold storage
  - `COOKING` = `KITCHEN` + `STOVE` — full kitchen environment
- **New location groups** in `KRCore.LOC`:
  - `MECHANIC` — auto-parts stores and garages (car batteries, gas cans)
  - `BAR` — bars, theatres and entertainment
  - `STOVE` — residential and commercial stoves
  - `KITCHEN_SAUCES` — kitchen sauces, meats and specific goods
  - `CAFETERIA` — cafeterias and dining areas
  - `SAFEHOUSE_FOOD` — safehouse food and supplies (mid/late phases)

### Changed
- All container names re-verified against `ProceduralDistributions` in **B42.19**.
  Names that don't exist in the running build are skipped silently, so an unknown
  group never breaks distribution.

## [1.0.0] — Initial release

### Added
- **Item Distribution API** (`KRCore.dist.add`) — registers items into
  `ProceduralDistributions` using named location groups.
- **Vehicle Distribution API** (`KRCore.dist.addVehicle`) — registers vehicles
  into `VehicleZoneDistribution`.
- **Care Package Protocol** (`KRCore.registerMod` / `KRCore.addContent`) — a
  lightweight registration system that lets KR mods declare themselves and
  exchange content additions without touching each other's code.
