-- client/tools.lua
-- World-side hints while the VULTURE is the held item, plus jam feedback.
-- Polls 4×/second while held; sleeps 500ms otherwise.

local ITEM_KEY  = 'whip_VULTURE'
local hintShown = false

local function setHint(text)
    if text then
        if hintShown ~= text then
            Whip.core:ShowText(text, 'hint')
            hintShown = text
        end
    elseif hintShown then
        Whip.core:HideText()
        hintShown = false
    end
end

local function findNearestLockedDoor(coords, range)
    local doors = Whip.core:GetDoorsNearby(coords, range)
    if not doors or #doors == 0 then return nil end

    local best, bestDist = nil, range + 0.001
    for _, door in ipairs(doors) do
        if door and door.doorId and door.x and door.y and door.z then
            local dist = #(coords - vector3(door.x, door.y, door.z))
            if dist <= range and dist < bestDist and Whip.core:IsDoorLocked(door.doorId) == true then
                best, bestDist = door, dist
            end
        end
    end
    return best
end

CreateThread(function()
    while true do
        local held   = Whip.isReady() and Whip.core:GetHeldItem()
        local isHeld = held and held.key == ITEM_KEY

        if isHeld then
            local coords     = GetEntityCoords(PlayerPedId())
            local lockedDoor = findNearestLockedDoor(coords, Config.Range.DoorHack)

            if lockedDoor then
                local label = lockedDoor.label or 'Electronic door'
                setHint(('🔒 %s in range — press [F6] or Use VULTURE'):format(label))
            elseif VultureFindNpc(Config.Range.NfcClone) then
                setHint('🏷 NPC in range — press [F6] or Use VULTURE to NFC clone')
            else
                setHint(nil)
            end
            Wait(250)
        else
            setHint(nil)
            Wait(500)
        end
    end
end)

-- ─── Radio Jam feedback (fired by the server to everyone in range) ───────────
RegisterNetEvent('whip_vulture:jammed', function(seconds, voiceHandled)
    Whip.core:Notify(('📶✖ Your radio is being jammed (%ds).'):format(seconds), 'error')

    -- Legacy pma-voice fallback (only when no WHIP voice system handled it server-side).
    if not voiceHandled and Config.PmaVoiceJam and GetResourceState('pma-voice') == 'started' then
        pcall(function() exports['pma-voice']:setVoiceProperty('radioEnabled', false) end)
        SetTimeout(seconds * 1000, function()
            pcall(function() exports['pma-voice']:setVoiceProperty('radioEnabled', true) end)
        end)
    end
end)
