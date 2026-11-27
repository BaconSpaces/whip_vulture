-- client/hud.lua
-- NUI bridge for the VULTURE menu.
-- Opens when the server fires 'whip_vulture:openMenu' (triggered by the
-- inventory's Use button via RegisterUseHandler → server/items.lua).

local menuOpen = false

-- ─── NPC finder (shared with client/tools.lua) ───────────────────────────────
-- Returns the closest living, non-player, on-foot ped within `range`, or nil.
function VultureFindNpc(range)
    local me      = PlayerPedId()
    local myPos   = GetEntityCoords(me)
    local best, bestDist = nil, range + 0.0

    for _, ped in ipairs(GetGamePool('CPed')) do
        if ped ~= me
           and DoesEntityExist(ped)
           and not IsPedAPlayer(ped)
           and not IsPedDeadOrDying(ped, true)
           and not IsPedInAnyVehicle(ped, false) then
            local d = #(GetEntityCoords(ped) - myPos)
            if d < bestDist then
                best, bestDist = ped, d
            end
        end
    end
    return best
end

-- ─── Open ────────────────────────────────────────────────────────────────────
RegisterNetEvent('whip_vulture:openMenu', function()
    if menuOpen then return end
    menuOpen = true

    -- Tell whip_core a custom screen is now up so it can pause its own overlays.
    Whip.core:SetScreenOpen(true, 'vulture')

    -- Block movement and camera controls while the menu is open.
    Whip.core:BlockControls('vulture', { groups = { 'move', 'look' } })

    -- Hand focus to the browser so mouse clicks and keyboard work.
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open' })
end)

-- ─── Close ───────────────────────────────────────────────────────────────────
local function closeMenu()
    if not menuOpen then return end
    menuOpen = false

    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })

    Whip.core:UnblockControls('vulture')
    Whip.core:SetScreenOpen(false, 'vulture')
end

-- ─── NUI callbacks ───────────────────────────────────────────────────────────
RegisterNUICallback('close', function(_, cb)
    closeMenu()
    cb({})
end)

RegisterNUICallback('signalScan', function(_, cb)
    closeMenu()
    TriggerServerEvent('whip_vulture:signalScan')
    cb({})
end)

RegisterNUICallback('doorHack', function(_, cb)
    closeMenu()
    TriggerServerEvent('whip_vulture:doorHack')
    cb({})
end)

RegisterNUICallback('nfcClone', function(_, cb)
    closeMenu()
    cb({})

    local npc = VultureFindNpc(Config.Range.NfcClone)
    if not npc then
        Whip.core:Notify(('No NPC within NFC range (%.1fm).'):format(Config.Range.NfcClone), 'error')
        return
    end
    if not NetworkGetEntityIsNetworked(npc) then
        Whip.core:Notify('That target has no readable tag.', 'error')
        return
    end
    TriggerServerEvent('whip_vulture:nfcClone', NetworkGetNetworkIdFromEntity(npc))
end)

RegisterNUICallback('radioJam', function(_, cb)
    closeMenu()
    TriggerServerEvent('whip_vulture:radioJam')
    cb({})
end)

RegisterNUICallback('subghzReplay', function(_, cb)
    closeMenu()
    TriggerServerEvent('whip_vulture:subghzReplay')
    cb({})
end)

-- ─── Escape / Back key closes the menu ───────────────────────────────────────
-- (NUI also handles Escape itself; this covers controller B-button.)
CreateThread(function()
    while true do
        if menuOpen then
            if IsControlJustReleased(0, 200) then closeMenu() end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

-- ─── Force-close if whip_core takes the screen back ──────────────────────────
AddEventHandler('whip_core:screen:closed', function(id)
    if id == 'vulture' and menuOpen then
        menuOpen = false
        SetNuiFocus(false, false)
        SendNUIMessage({ action = 'close' })
    end
end)

-- ─── Safety: never leave the cursor stuck if the resource restarts ───────────
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and menuOpen then
        SetNuiFocus(false, false)
    end
end)

-- ─── Open without the inventory Use button ───────────────────────────────────
-- /vulture or the key below (rebindable in Settings → Key Bindings → FiveM).
-- The server checks that you actually own the item.
RegisterCommand('vulture', function()
    TriggerServerEvent('whip_vulture:open')
end, false)

RegisterKeyMapping('vulture', 'Open VULTURE device', 'keyboard', 'F6')
