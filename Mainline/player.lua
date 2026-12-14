---@type "WeaponSwingTimer"
local addon_name = select(1, ...)
---@class addon_data
local addon_data = select(2, ...)
local L = addon_data.localization.get

local player                = addon_data.player

function player.OnPlayerSwingMainHand(swingDuration)
    player.flagSwingError = false

    player.ResetMainSwingTimer()

    if player.mainSpeedSecret or swingDuration ~= player.mainSpeed then
        player.SetMainWeaponSpeed(swingDuration)
    end

    if player.hasOffHand and addon_data.settings.player.advanced_speed_scaling then
        player.SetOffWeaponSpeed(player.speedScale * player.offSpeedBase)
    end

    if player.hasShield or not (player.hasTwoHand or player.hasOffHand) then
        player.delayOffHand = true
    end
end

function player.OnPlayerSwingOffHand(swingDuration)
    player.flagSwingError = false

    player.ResetOffSwingTimer()

    if player.offSpeedSecret or swingDuration ~= player.offSpeed then
        player.SetOffWeaponSpeed(swingDuration)
    end

    if addon_data.settings.player.advanced_speed_scaling then
        player.SetMainWeaponSpeed(player.speedScale * player.mainSpeedBase)
    end

    player.delayOffHand = false
end

local PARRY_ANIMATION_BUFFER = 0.5 -- perhaps make this dynamic based on player animations (swings?) if possible?

function player.OnUnitCombat(event)
    if event == "PARRY" then
        local maxParryHaste = player.mainSpeed * 0.8 + PARRY_ANIMATION_BUFFER -- 0.01 safety factor due to player progress check requiring > 0 swing timer. Ugly bandaid.
        local ts = GetTimePreciseSec()

        local dtReset = ts - player.tsPrevMhSwing
        addon_data.utils.DebugPrint("UNIT_COMBAT Parry dtReset?", dtReset)
        if dtReset < PARRY_ANIMATION_BUFFER then
            addon_data.utils.DebugPrint("parry ignored, too close to swing")
        else
            addon_data.utils.DebugPrint("parry haste")
            if player.mainSwingTimer < maxParryHaste then
                player.mainSwingTimer = max(player.mainSwingTimer + player.mainSpeed * 0.4, maxParryHaste)
            end
        end
    end
end

function player.OnPlayerTargetChanged()
    local targetGUID = UnitGUID("target")
    if targetGUID then
        player.LimitOffSwingTimer()
        player.StartTargetSwapping()
    else
        player.isAttacking = false
    end
end