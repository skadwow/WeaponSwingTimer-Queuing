---@type "WeaponSwingTimer"
local addon_name = select(1, ...)
---@class addon_data
local addon_data = select(2, ...)
local L = addon_data.localization.get

local castbar               = addon_data.castbar

function castbar.OnUnitCombat(event)
    if event == "WOUND" then
        castbar.CastPushback()
    end
end

function castbar.OnUnitSpellCastSent(spellID)
    castbar.StartCastingSpell(spellID)
end