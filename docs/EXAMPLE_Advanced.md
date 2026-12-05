# Advanced Example — Tiers, Overrides, Vehicles & Care Packages

Everything the KR mods use internally, and the runtime details behind it. Assumes
you've read the **[Simple Example](EXAMPLE_Simple.md)**.

---

## 1. Probability tiers (H / M / L)

Define per-item tiers once and reference them across groups. Retuning an item's
overall rarity then becomes a **one-line change** instead of editing every entry.

```lua
local P = {
    GPS   = { H = 0.20, M = 0.10, L = 0.05 },
    CHIPS = { H = 0.45, M = 0.25, L = 0.10 },
}
```

## 2. DEV_MODE

A single switch that forces every probability high so items flood containers during
testing. **Never ship with it on.**

```lua
local DEV_MODE = false
local DEV      = 10.0

if DEV_MODE then
    for _, tiers in pairs(P) do
        tiers.H, tiers.M, tiers.L = DEV, DEV, DEV
    end
    print("[YourMod] DEV_MODE ON — probabilities forced to " .. DEV)
end
```

## 3. `custom` container overrides

`custom` targets a raw `ProceduralDistributions.list` container by its internal
name:

```lua
custom = {
    { name = "CrateBatteries",  prob = 0.50 },
    { name = "GunStoreCounter", prob = 0.10 },
}
```

**Determinism rule:** for each item, CoreOS processes `custom` **before** groups,
and the **first** insertion into a given container wins. So if `CrateBatteries` also
belongs to a group you passed, the `custom` value (`0.50`) is the one that applies —
letting you pin a single container higher or lower than its group without giving up
the group. Unknown `custom` names print a `WARN`; unknown names *inside groups* are
skipped silently (groups deliberately mix B41/B42 names).

## 4. Full advanced distribution file

```lua
-- YourMod_Distribution.lua  (.../media/lua/server/)
local TAG = "[YourMod] "

-- ---- config ----
local DEV_MODE = false
local DEV      = 10.0
local P = {
    GPS = { H = 0.20, M = 0.10, L = 0.05 },
    VAN = { RESIDENTIAL = 1, TRAFFIC = 1 },
}
if DEV_MODE then
    P.GPS.H, P.GPS.M, P.GPS.L = DEV, DEV, DEV
    print(TAG .. "DEV_MODE ON")
end

-- ---- guard ----
if not KRCore then
    print(TAG .. "ERROR: KRCore not loaded. Nothing registered.")
    return
end

-- ---- items ----
KRCore.dist.add("Base.MilitaryGPS", {
    TACTICAL   = P.GPS.H,   -- MILITARY + SURVIVAL (combo)
    ELECTRONIC = P.GPS.M,
    SPECIAL    = P.GPS.H,
    custom = {
        { name = "GunStoreCounter", prob = P.GPS.M },
        { name = "PawnShopTools",   prob = P.GPS.L },
    },
})

-- ---- vehicles ----
KRCore.dist.addVehicle("Base.SupplyVan", P.VAN)   -- RESIDENTIAL + TRAFFIC groups

print(TAG .. "Registration queued.")
```

## 5. Vehicles

`addVehicle(id, zones)` writes into `VehicleZoneDistribution`, mirroring `dist.add`:
each name resolves as a **zone group** (`KRCore.VZONE`) → **combo** (`KRCore.VCOMBO`) →
**raw PZ zone** (backward compat), with a `custom` override list and per-vehicle dedupe.
The value is a `spawnChance` (weight inside the zone; use `1-3` for a rare modded vehicle).

```lua
KRCore.dist.addVehicle("Base.SupplyVan", {
    RESIDENTIAL = 1,     -- group: parkingstall/good/medium/bad
    TRAFFIC     = 1,     -- group: all 4 jam directions (one write; they share a table)
    custom = { { name = "junkyard", chance = 3 } },   -- raw zone + optional index
})
```

Dedupe is by the zone's **vehicle table**, so aliased zones (`trafficjamn/s/e/w`;
`business2..12`) are written once. Vehicles are processed later than items — on
`OnInitWorld` (see the timeline below), because `VehicleZoneDistribution` isn't ready
during `OnPostDistributionMerge`.

> Full how-to in **[EXAMPLE_Vehicles.md](EXAMPLE_Vehicles.md)**; every group → zones in
> **[GROUPS_VEHICLES.md](../GROUPS_VEHICLES.md)**.

## 6. Care Package protocol (add-on architecture) - (This is for my mods, I decided to include it because it's in the code. You don't need to know this if the only thing you're going to use is item distribution)

Lets an **add-on** mod push content into a **host** mod with no shared code and no
hard load-order requirement between the two — CoreOS brokers it.

**Host** declares itself and a handler:

```lua
KRCore.registerMod("KRTacticalOS", {
    version = "1.0",
    onContentAdded = function(contentType, data)
        if contentType == "weapon" then
            KRTactical.registerWeapon(data)
        end
    end,
})
```

**Add-on** pushes content to that host:

```lua
KRCore.addContent("KRTacticalOS", "weapon", { id = "Base.M9Bayonet" --[[ , ... ]] })
```

Both calls happen at file load. On `OnPostDistributionMerge`, CoreOS runs the
content queue: for each entry it looks up the target in the registry and invokes its
`onContentAdded` (guarded by `pcall`, so a faulty callback can't take down the
event). If the target isn't registered by then, the entry is dropped with a single
`WARN`. `contentType` and `data` are an open contract — the host mod defines their
shape.

---

# Technical appendix

## Event timeline (B42)

1. **File load** — with order fixed by `require`. `dist.add`, `addVehicle`,
   `registerMod` and `addContent` only fill internal queues; nothing is written yet.
2. **`OnPostDistributionMerge`** — runs `processContentQueue()` then
   `processDistributions()`. This fires *after* the vanilla distribution merge and
   *before* `ItemPickerJava.Parse()`, which is exactly why items inserted here are
   visible in the world.
3. **`OnInitWorld`** — runs `processVehicleDistributions()`, the first point where
   `VehicleZoneDistribution` is fully initialized.

## Load-order guarantee

`require=KRCoreOS` loads CoreOS before dependent mods. Inside CoreOS, the `server/`
folder plus alphabetical file names load `KRCore_API` → `KRCore_Locations` →
`KRCore_LocationsVehicles` → `KRCore_Server`, so the API and the group tables (item
`KRCore.LOC`/`COMBO` and vehicle `KRCore.VZONE`/`VCOMBO`) exist before the processor runs.

## Probability semantics

`prob` is the chance that **one container** holds the item: `0.30` = 30%.

The game doesn't read a probability. Each container rolls `rolls` times, and every roll
spawns an item with `weight × 100 × lootSetting` out of 10,000
(`ItemPickerJava.getActualSpawnChance`). So CoreOS converts `prob` into the weight that
gives exactly that chance in each container (Build 42):

```
perRoll = 1 - (1 - prob) ^ (1 / rolls)
weight  = perRoll × 10000 / (100 × 0.6)     -- 0.6 = default B42 loot setting
```

- A container with more rolls gets a lower weight, so the chance per container is the
  same everywhere in the group.
- The server's loot settings scale it like any vanilla item (`0.6` is the default for
  every loot category in B42).
- Zones with many zombies add the game's usual bonus on top: up to about 0.8% per roll.
- `prob` of 1 or more is capped at 99% (handy for a `DEV_MODE`).
- `KRCore.weightFor(prob, rolls)` is public if you need the same number.

Before 1.3.0, `prob` was inserted as the raw weight, so `0.30` gave well under 1% per
container.

## De-duplication

Each item carries a `usedContainers` set during processing. Because groups can
overlap (e.g. `GarageMechanics` is in both `INDUSTRIAL` and `MECHANIC`, and every
combo overlaps its sub-groups), the set guarantees an item is inserted **at most once
per container**. The first write wins — which is what makes the `custom` override
deterministic.

## Cross-build safety

Container names are resolved against the running build's `ProceduralDistributions.list`;
any name that doesn't exist is skipped silently. The same `dist.add` call therefore
works unchanged on B41 and B42 — no build branching in your code.

---

See also: **[GROUPS.md](../GROUPS.md)** (every group → container mapping) ·
**[README.md](../README.md)** (API reference).
