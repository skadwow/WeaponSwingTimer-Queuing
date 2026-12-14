---@type "WeaponSwingTimer"
local addon_name = select(1, ...)
---@class addon_data
local addon_data = select(2, ...)
local L = addon_data.localization.get

local hunter                = addon_data.hunter

local FEIGN_IDS             = addon_data.spells.GetSpellIDs(L"Feign Death")
local TSA_IDS               = addon_data.spells.GetSpellIDs(L"Trueshot Aura")
local AIMED_IDS             = addon_data.spells.GetSpellIDs(L"Aimed Shot")
local WEAPON_SHOOT_IDS      = addon_data.spells.GetSpellIDs(
    L"Shoot Bow",
    L"Throw",
    L"Shoot Gun",
    L"Shoot Crossbow"
)

function hunter.OnUnitSpellCastSucceeded(spellID)
    hunter.casting = false
    if AIMED_IDS[spellID] then
        hunter.ResetShotTimer()
        hunter.shotTimer = hunter.windupSpeed + hunter.shootSpeed
    elseif FEIGN_IDS[spellID] then
        hunter.FeignStatus = true
        hunter.FeignDeath()
    elseif TSA_IDS[spellID] then
        hunter.FeignDeath()
    elseif WEAPON_SHOOT_IDS[spellID] then
        hunter.isShooting = false
    end
end

function hunter.OnPlayerSwing(swingDuration)
    hunter.FeignFullReset = false
    hunter.last_shot_time = GetTime()
    addon_data.player.rangedSpeedSecret = false
    addon_data.player.SetRangedWeaponSpeed(swingDuration)
    hunter.ResetShotTimer()
end