---@type "WeaponSwingTimer"
local addon_name = select(1, ...)
---@class addon_data
local addon_data = select(2, ...)
local L = addon_data.localization.get

local core                  = addon_data.core
local castbar               = addon_data.castbar
local hunter                = addon_data.hunter
local player                = addon_data.player
local queuing               = addon_data.queuing
local utils                 = addon_data.utils

local frame                 = core.core_frame

local EVENTS = {
    "ADDON_RESTRICTION_STATE_CHANGED",
    "PLAYER_SWING",
    "UNIT_COMBAT",
}
for _, event in ipairs(EVENTS) do
    tinsert(core.events, event)
end

do
    local COMBAT                = Enum.AddOnRestrictionType.Combat
    local INACTIVE              = Enum.AddOnRestrictionState.Inactive

    function frame:ADDON_RESTRICTION_STATE_CHANGED(type, state)
        if state == INACTIVE then
            local attackSpeed = UnitAttackPower("player")
            if not issecretvalue(attackSpeed) and attackSpeed ~= 0 then
                player.OnAttackSpeedChanged()
            end
        end
    end
end

do
    local MAINHAND              = Enum.PlayerSwingType.MainHand
    local OFFHAND               = Enum.PlayerSwingType.OffHand
    local RANGED                = Enum.PlayerSwingType.Ranged

    function frame:PLAYER_SWING(swingDuration, swingType)
        if swingType == MAINHAND then
            utils.DebugPrint("MAINHAND")
            player.OnPlayerSwingMainHand(swingDuration)
            queuing.OnPlayerSwingMainHand()
            hunter.shotTimer = player.rangedSpeed + hunter.shootSpeed
        elseif swingType == OFFHAND then
            utils.DebugPrint("OFFHAND")
            player.OnPlayerSwingOffHand(swingDuration)
        elseif swingType == RANGED then
            hunter.OnPlayerSwing(swingDuration)
        end
    end
end

function frame:PLAYER_TARGET_CHANGED()
    player.OnPlayerTargetChanged()
    queuing.OnPlayerTargetChanged()
end

function frame:UNIT_COMBAT(unitTarget, event)
    if unitTarget == "player" then
        player.OnUnitCombat(event)
        if player.class == "HUNTER" then
            castbar.OnUnitCombat(event)
        end
    end
end

function frame:UNIT_SPELLCAST_SENT(unitTarget, _, _, spellID)
    if unitTarget == "player" then
        queuing.OnUnitSpellCastSent(unitTarget, spellID)
        hunter.OnUnitSpellCastSent(spellID)
        castbar.OnUnitSpellCastSent(spellID)
    end
end