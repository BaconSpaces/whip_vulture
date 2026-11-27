fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'whip_vulture'
author 'WhipFX'
description 'VULTURE — a handheld RF multi-tool item. Signal scan, door bypass, NFC clone, radio jam, sub-GHz replay.'
version '1.0.6'

dependency 'whip_core'
whip_requires '1.0'

shared_scripts {
    -- whip's satellite helper first; Whip.register re-runs on every core restart.
    '@whip_core/lib/satellite.lua',

    'config.lua',          -- tuneable values and coordinates
    'shared/settings.lua', -- the config page shown in /whip → Settings
}

server_scripts {
    'server/items.lua',    -- RegisterItem, RegisterUseHandler, context actions
    'server/tools.lua',    -- every SecureEvent handler: scan, clone, jam, replay, door
    'server/admin.lua',    -- give-vulture dev command
}

client_scripts {
    'client/hud.lua',      -- the on-screen VULTURE UI (NUI bridge)
    'client/tools.lua',    -- the tool prompts, animations, door/NPC nearby checks
}

ui_page 'html/index.html'
nui_callback_strict_mode 'true'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',

    -- Inventory icon (512 × 512, transparent PNG or WebP).
    -- Drop whip_VULTURE.png (or .webp) here; whip_core loads it by the item key.
    'html/img/items/whip_VULTURE.png',
}
