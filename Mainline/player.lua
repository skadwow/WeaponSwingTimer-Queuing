---@type "WeaponSwingTimer"
local addon_name = select(1, ...)
---@class addon_data
local addon_data = select(2, ...)
local L = addon_data.localization.get

local player                = addon_data.player

--local isEarlyAttack         = false
--local tsEarlyAttack         = 0
--local didSkipAttack         = false

function addon_data.player.OnPlayerSwingMainHand(swingDuration)
    local ts = GetTimePreciseSec()

    --if not player.flagSwingError and player.mainSwingTimer < player.mainSpeed * (player.tsPrevSpeed > player.tsPrevMhSwing and 0.8 or 0.95) then
    --    isEarlyAttack = true
    --    tsEarlyAttack = ts
    --    addon_data.utils.DebugPrint("MH, early attack!")
    --else
    --    isEarlyAttack = false
    --    addon_data.utils.DebugPrint("MH")
    --end

    player.flagSwingError = false

    if player.mainSpeedSecret or player.mainSpeed ~= swingDuration then
        player.mainSpeedSecret = false
        player.SetMainWeaponSpeed(swingDuration)

        if player.offSpeedSecret then
            if player.tsPrevOhSwing < player.tsPrevSpeed then
                local dt = ts - player.tsPrevSpeed
                local offSwingTimer = player.offSwingTimer
                offSwingTimer = offSwingTimer - dt
                offSwingTimer = offSwingTimer * player.mainSpeed / player.mainSpeedPrev
                player.offSwingTimer = offSwingTimer + dt
            end
            player.SetOffWeaponSpeed(player.speedScale * player.offSpeedBase)
        end
    end
    player.ResetMainSwingTimer()

    --if not isEarlyAttack then
    --    didSkipAttack = false
    --    player.ResetMainSwingTimer()
    --else
    --    didSkipAttack = true
    --    addon_data.utils.DebugPrint("  skipped!")
    --    if player.mainSpeedChanged then
    --        player.mainSwingTimer = player.mainSwingTimer * player.mainSpeed / player.mainSpeedPrev
    --    end
    --end

    if player.hasShield or not (player.hasTwoHand or player.hasOffHand) then
        player.delayOffHand = true
    end
end

function addon_data.player.OnPlayerSwingOffHand(swingDuration)
    local ts = GetTimePreciseSec()

    player.flagSwingError = false

    if player.offSpeedSecret or player.offSpeed ~= swingDuration then
        player.offSpeedSecret = false
        player.SetOffWeaponSpeed(swingDuration)

        if player.mainSpeedSecret then
            if player.tsPrevMhSwing < player.tsPrevSpeed then
                local dt = ts - player.tsPrevSpeed
                local mainSwingTimer = player.mainSwingTimer
                mainSwingTimer = mainSwingTimer - dt
                mainSwingTimer = mainSwingTimer * player.offSpeed / player.offSpeedPrev
                player.mainSwingTimer = mainSwingTimer + dt
            end
            player.SetMainWeaponSpeed(player.speedScale * player.mainSpeedBase)
        end
    end
    player.ResetOffSwingTimer()

    player.delayOffHand = false
end

local PARRY_ANIMATION_BUFFER = 0.5 -- perhaps make this dynamic based on player animations (swings?) if possible?

function addon_data.player.OnUnitCombat(event)
    if event == "PARRY" then
        local maxParryHaste = player.mainSpeed * 0.8 + PARRY_ANIMATION_BUFFER -- 0.01 safety factor due to player progress check requiring > 0 swing timer. Ugly bandaid.
        local ts = GetTimePreciseSec()

        --addon_data.utils.DebugPrint("UNIT_COMBAT Parry didSkipAttack?", didSkipAttack)
        --if didSkipAttack then
        --    local dtSkip = ts - tsEarlyAttack
        --    addon_data.utils.DebugPrint(" * dtSkip?", dtSkip)
        --    if dtSkip < PARRY_ANIMATION_BUFFER then
        --        addon_data.utils.DebugPrint("parry delayed reset T+", dtSkip)
        --        player.ResetMainSwingTimer(dtSkip)
        --    else
        --        addon_data.utils.DebugPrint("parry haste")
        --        if player.mainSwingTimer < maxParryHaste then
        --            addon_data.player.mainSwingTimer = min(player.mainSwingTimer + player.mainSpeed * 0.4, maxParryHaste)
        --        end
        --    end
        --else
        --    local dtReset = ts - player.tsPrevMhSwing
        --    addon_data.utils.DebugPrint(" * dtReset?", dtReset)
        --    if dtReset < PARRY_ANIMATION_BUFFER then
        --        addon_data.utils.DebugPrint("parry ignored, too close to swing")
        --    else
        --        addon_data.utils.DebugPrint("parry haste")
        --        if player.mainSwingTimer < maxParryHaste then
        --            addon_data.player.mainSwingTimer = max(player.mainSwingTimer + player.mainSpeed * 0.4, maxParryHaste)
        --        end
        --    end
        --end

        local dtReset = ts - player.tsPrevMhSwing
        addon_data.utils.DebugPrint("UNIT_COMBAT Parry dtReset?", dtReset)
        if dtReset < PARRY_ANIMATION_BUFFER then
            addon_data.utils.DebugPrint("parry ignored, too close to swing")
        else
            addon_data.utils.DebugPrint("parry haste")
            if player.mainSwingTimer < maxParryHaste then
                addon_data.player.mainSwingTimer = max(player.mainSwingTimer + player.mainSpeed * 0.4, maxParryHaste)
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