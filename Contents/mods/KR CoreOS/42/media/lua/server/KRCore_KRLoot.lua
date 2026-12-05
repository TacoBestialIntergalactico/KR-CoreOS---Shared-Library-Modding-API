-- ==========================================================================
-- KR CoreOS - KR Loot Override v1.3.1 B42.22.2 (Server)
-- Copyright (C) 2026 D4RK-C0MP4N1. Licensed under the MIT License (see LICENSE).
-- ==========================================================================
--
-- Temporary: until each KR mod ships its own loot settings, the items of the
-- KR mods spawn at fixed chances per container. Each item keeps the containers
-- its mod gives it: its H tier becomes 4%, its M tier 2% and its L tier 1.5%
-- (3%, 1.5% and 1% for late-game items). A tier at 0 is dropped. Items of any
-- other mod are never touched, and values that match no tier (DEV_MODE) pass
-- unchanged.
-- Generated from the KR distribution files; turn it off with enabled = false.
--
-- ==========================================================================

KRCore.krLoot = {
    enabled = true,
    rules = {
        normal = { 0.04, 0.02, 0.015 },
        high   = { 0.03, 0.015, 0.01 },
    },
    -- item = { H, M, L as its mod defines them, rule }
    items = {
        -- SolarOS
        ["Base.KRSolarChargerSmall"] = { 0.14, 0.12, 0.10, "normal" },
        ["Base.KRSolarBatteryM"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRSolarBatteryT"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRSolarCharger"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRSolarBatteryL"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRSolarGenerator"] = { 0.08, 0.07, 0.06, "normal" },
        ["Base.KRSolarIndustrialBattery"] = { 0.05, 0.04, 0.03, "high" },
        ["Base.KRBatteryCell"] = { 0.16, 0.14, 0.12, "normal" },
        ["Base.KRPhotovoltaicPlate"] = { 0.16, 0.14, 0.12, "normal" },
        ["Base.KRSolarMag_Chargers"] = { 0.18, 0.16, 0.12, "normal" },
        ["Base.KRSolarMag_Batteries"] = { 0.18, 0.16, 0.12, "normal" },
        ["Base.KRSolarMag_Generator"] = { 0.12, 0.10, 0.08, "normal" },
        ["Base.KRSolarMag_Industrial"] = { 0.10, 0.09, 0.08, "high" },
        ["Base.KRSolarMag_Defense"] = { 0.18, 0.16, 0.12, "normal" },
        ["Base.KRSolarMag_ElecWeapons"] = { 0.18, 0.16, 0.12, "normal" },
        ["Base.KRSolarGrenadeScorched"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRSolarKit_Wiring"] = { 0.12, 0.10, 0.08, "normal" },
        ["Base.KRSolarKit_Structure"] = { 0.12, 0.10, 0.08, "normal" },
        ["Base.KRSolarKit_Power"] = { 0.12, 0.10, 0.08, "normal" },
        ["Base.KRSolarWeaponElectrifier"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRSolarTaser"] = { 0.10, 0.08, 0.04, "normal" },
        ["Base.KRSolarTaserCartridge"] = { 0.12, 0.10, 0.08, "normal" },
        ["Base.KRSolarGrenadeSafe"] = { 0.14, 0.08, 0.06, "normal" },
        ["Base.KRSolarGrenadeLethal"] = { 0.14, 0.08, 0.06, "normal" },
        -- SolarOS Fuel
        ["Base.KRFuelCanister"] = { 0.16, 0.12, 0.08, "normal" },
        ["Base.KRFuelJerryCan"] = { 0.12, 0.08, 0.04, "normal" },
        ["Base.KRFuelCharger"] = { 0.09, 0.08, 0.07, "normal" },
        ["Base.KRFuelGenerator"] = { 0.07, 0.06, 0.05, "normal" },
        ["Base.KRFuelIndustrialDrum"] = { 0.08, 0.07, 0.06, "high" },
        ["Base.KRFuelMag_ChargerCan"] = { 0.16, 0.14, 0.12, "normal" },
        ["Base.KRFuelMag_GenJerry"] = { 0.14, 0.12, 0.10, "normal" },
        -- SolarOS Lights
        ["Base.KRGardenLamp"] = { 0.12, 0.10, 0.08, "normal" },
        ["Base.KRLightBar"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRFloodlight"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRLightsMag"] = { 0.20, 0.12, 0.08, "normal" },
        -- FriOS
        ["Base.KRFCooler"] = { 0.10, 0.08, 0.07, "normal" },
        ["Base.KRFFridge"] = { 0.09, 0.08, 0.07, "normal" },
        ["Base.KRFFreezer"] = { 0.08, 0.07, 0.06, "high" },
        ["Base.KRFStoveS"] = { 0.10, 0.08, 0.07, "normal" },
        ["Base.KRFStoveL"] = { 0.08, 0.07, 0.06, "high" },
        ["Base.KRFCore"] = { 0.12, 0.10, 0.08, "normal" },
        ["Base.KRFCharger"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRFCoolingUnit"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRFHeatingUnit"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRFMag_A"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRFMag_B"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRFMag_C"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRFMag_D"] = { 0.10, 0.08, 0.06, "normal" },
        -- FriOS Bags
        ["Base.KRFBagDuffel"] = { 0.14, 0.10, 0.06, "normal" },
        ["Base.KRFBagHiking"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRFBagFreezer"] = { 0.08, 0.06, 0.04, "high" },
        ["Base.KRFMag_Bags"] = { 0.14, 0.10, 0.08, "normal" },
        ["Base.KRFMag_Cryo"] = { 0.08, 0.06, 0.04, "high" },
        -- FriOS Ice
        ["Base.KRFIcePack"] = { 0.20, 0.18, 0.16, "normal" },
        ["Base.KRFEndoPack"] = { 0.20, 0.18, 0.16, "normal" },
        ["Base.KRFThermogel"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRFEndoIndust"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRFDryIceGel"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRFGiantIceCube"] = { 0.07, 0.07, 0.07, "normal" },
        -- TakOS
        ["Base.KRTakOS_CargoPack"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_CargoPackBridges"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRTakOS_ButtPack"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_ButtPackMetal"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRTakOS_TackPackCargo"] = { 0.08, 0.06, 0.04, "normal" },
        ["Base.KRTakOS_TackPackCargoBridges"] = { 0.07, 0.05, 0.03, "normal" },
        ["Base.KRTakOS_TackPackCargoM"] = { 0.06, 0.04, 0.02, "normal" },
        ["Base.KRTakOS_TackPackCargoMBridges"] = { 0.05, 0.03, 0.01, "normal" },
        ["Base.KRTakOS_MagTackPack"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_MagCargo"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_MaskCarbon"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_FX05"] = { 0.12, 0.10, 0.08, "normal" },
        ["Base.KRTakOS_FX50"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_50BMGBox"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_50BMGBullets"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_50BMGMag"] = { 0.12, 0.10, 0.08, "normal" },
        ["Base.KRTakOS_MaskHardman"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_MaskZeroEnigma"] = { 0.10, 0.08, 0.06, "normal" },
        ["Base.KRTakOS_MaskKhan"] = { 0.10, 0.08, 0.06, "normal" },
        -- TakOS Ruck
        ["Base.KRTakOS_ALICE"] = { 0.15, 0.10, 0.05, "normal" },
        ["Base.KRTakOS_Hiking"] = { 0.20, 0.15, 0.10, "normal" },
        ["Base.KRTakOS_Duffel"] = { 0.20, 0.15, 0.10, "normal" },
        ["Base.KRTakOS_Hydration"] = { 0.20, 0.15, 0.10, "normal" },
    },
}

-- Chance for one container: the KR rule for KR items, the mod's own otherwise.
function KRCore.krLootChance(item, prob)
    local k = KRCore.krLoot
    local e = k.enabled and k.items[item]
    if not e then return prob end
    local rule = k.rules[e[4]]
    for i = 1, 3 do
        if prob == e[i] then return rule[i] end
    end
    return prob
end
