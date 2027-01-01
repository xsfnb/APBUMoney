-- Author: xsfnb | Official repository: https://github.com/xsfnb/APBUMoney | License: MIT
--[[
    APBUMoney - standalone UE4SS Lua mod for ALL PASSENGERS BUCKLE UP (Demo)

    F8 adds company money:
      * host / server authority only
      * each press adds MONEY_ADD_AMOUNT to TJGameState.Money
      * stops at MONEY_CAP (default $99,999)
      * only changes Money; QuotaEarned / Quota / day / flights are untouched

    Tested against UE4SS 4.0.0 and game build 27472029.
    MIT License - see LICENSE.
--]]

local UEHelpers = require("UEHelpers")

local MOD = "[APBUMoney]"

local MONEY_KEY = Key.F8
local MONEY_ADD_AMOUNT = 10000
local MONEY_CAP = 99999
local AUTHORITY_ROLE = 3

local function log(message)
    print(string.format("%s %s\n", MOD, message))
end

local function isValid(obj)
    if obj == nil then return false end
    local ok, result = pcall(function() return obj:IsValid() end)
    return ok and result == true
end

local function getAircraft()
    local ok, gs = pcall(function() return FindFirstOf("TJGameState") end)
    if not ok or not isValid(gs) then return nil end
    local plane = nil
    pcall(function() plane = gs.Plane end)
    if isValid(plane) then return plane end
    return nil
end

local function getLocalPlayerState()
    local ok, controller = pcall(function()
        return UEHelpers.GetPlayerController()
    end)
    if not ok or not isValid(controller) then return nil end
    local ps = nil
    pcall(function() ps = controller.PlayerState end)
    if isValid(ps) then return ps end
    return nil
end

local function isHostAuthority()
    local ps = getLocalPlayerState()
    if isValid(ps) then
        local ok, host = pcall(function() return ps.bHost == true end)
        if ok and host == true then return true end
    end
    local plane = getAircraft()
    if isValid(plane) then
        local role = nil
        pcall(function() role = plane.Role end)
        if tonumber(role) == AUTHORITY_ROLE then return true end
    end
    return false
end

local function addMoneyHost()
    if not isHostAuthority() then
        log("Money: skipped - host/authority only")
        return
    end
    local okFind, gs = pcall(function() return FindFirstOf("TJGameState") end)
    if not okFind or not isValid(gs) then
        log("Money: waiting - TJGameState is not available")
        return
    end
    local okRead, currentValue = pcall(function() return gs.Money end)
    local current = nil
    if okRead then current = tonumber(currentValue) end
    if current == nil then
        log("Money: TJGameState.Money is not readable")
        return
    end
    if current >= MONEY_CAP then
        log(string.format("Money: already at cap ($%.0f, cap=$%d) - no change", current, MONEY_CAP))
        return
    end

    local target = current + MONEY_ADD_AMOUNT
    if target > MONEY_CAP then target = MONEY_CAP end
    local okDirect = pcall(function() gs.Money = target end)
    local after = nil
    pcall(function() after = tonumber(gs.Money) end)
    local okSetProperty = false
    if after == nil or math.abs(after - target) > 0.5 then
        okSetProperty = pcall(function() gs:SetPropertyValue("Money", target) end)
        pcall(function() after = tonumber(gs.Money) end)
    end
    if after == nil or math.abs(after - target) > 0.5 then
        log(string.format(
            "Money: failed to write TJGameState.Money (current=%s target=%s direct=%s setProperty=%s readback=%s)",
            tostring(current), tostring(target), tostring(okDirect), tostring(okSetProperty), tostring(after)
        ))
        return
    end
    local phase = nil
    pcall(function() phase = tonumber(gs.Phase) end)
    log(string.format(
        "Money: $%.0f -> $%.0f (+$%.0f, cap=$%d, host=true, phase=%s)",
        current, after, after - current, MONEY_CAP, tostring(phase)
    ))
end

RegisterKeyBind(MONEY_KEY, function()
    ExecuteInGameThread(function()
        local ok, err = pcall(addMoneyHost)
        if not ok then
            log("Error: " .. tostring(err))
        end
    end)
end)

log(string.format(
    "Loaded. F8 = add $%d to company money (host/authority only, cap $%d)",
    MONEY_ADD_AMOUNT, MONEY_CAP
))

log("Author: xsfnb | Official repository: https://github.com/xsfnb/APBUMoney | License: MIT")
