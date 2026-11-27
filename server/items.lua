-- server/items.lua
-- Registers the whip_VULTURE item with whip_core and handles its use.
-- The use handler simply tells the client to open the VULTURE menu NUI.
-- The item is not consumed on use — the VULTURE is a persistent tool.

local function onUse(source, item)
    local player = Whip.core:GetPlayer(source)
    if not player then return false end
    if player.isDead then
        Whip.core:NotifyPlayer(source, 'You are too injured to use the VULTURE.', 'error')
        return false
    end

    -- Tell the client to open the NUI menu.
    TriggerClientEvent('whip_vulture:openMenu', source)

    -- The VULTURE is a persistent tool and must never be consumed.
    -- Returning false tells whip_core "nothing was used up".
    -- Safety net: if the core removed one anyway, hand it back.
    local before = Whip.core:GetItemCount(source, 'whip_VULTURE') or 0
    SetTimeout(750, function()
        if before > 0 and GetPlayerName(source) then
            local now = Whip.core:GetItemCount(source, 'whip_VULTURE') or 0
            if now < before then
                Whip.core:AddItem(source, 'whip_VULTURE', before - now)
            end
        end
    end)
    return false
end

-- Open request from the /vulture command or keybind (client/hud.lua).
-- Same checks as the inventory Use button, plus the player must own the item.
local function onOpenRequest(source, player)
    if not Whip.core:HasItem(source, 'whip_VULTURE', 1) then
        Whip.core:NotifyPlayer(source, 'You do not have the VULTURE.', 'error')
        return
    end
    onUse(source)
end

Whip.register(function()
    Whip.core:SecureEvent('whip_vulture:open', { rateLimit = 1000 }, onOpenRequest)

    Whip.core:RegisterItem('whip_VULTURE', {
        name   = 'VULTURE',
        desc   = 'A compact multi-tool that speaks every wireless protocol. '
              .. 'Signal scan, NFC clone, door bypass, sub-GHz replay, radio jam. '
              .. 'Press USE to open the tool menu.',
        weight = Config.Weight,
        stack  = false,
        usable = true,     -- required for the inventory's Use button
    })

    -- RegisterUseHandler makes the item show a "Use" button in the inventory.
    Whip.core:RegisterUseHandler('whip_VULTURE', onUse)

    -- Right-click context action: Inspect (reads the stored tag)
    Whip.core:RegisterContextAction('whip_VULTURE', 'vulture.inspect', {
        label = 'Inspect VULTURE',
        icon  = 'info',
        run   = function(src, item)
            local tag = Whip.core:GetPlayerFlag(src, 'vulture_nfcTag') or 'none'
            Whip.core:NotifyPlayer(src,
                ('VULTURE fw 1.0 — NFC tag stored: %s'):format(tag), 'info')
        end,
    })
end)
