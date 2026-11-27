-- server/tools.lua
-- SecureEvent handlers for every VULTURE action.
-- All state decisions live here; the client only asks.

-- ─── Per-player cooldown tracking ────────────────────────────────────────────
-- key: source, value: table of { [toolName] = expiry (os.time()) }
local cooldowns = {}

-- Radio-jam registry: [serverId] = os.time() expiry. Read via the IsJammed export.
local jammed = {}

-- NPC clone lockout: [npcNetId] = os.time() expiry (same NPC can't be skimmed twice quickly).
local npcLockout = {}

exports('IsJammed', function(src)
    local id = tonumber(src)
    if not id then return false end
    local exp = jammed[id]
    if exp ~= nil then
        if os.time() < exp then return true end
        jammed[id] = nil
    end
    if Whip.voiceSystem() then
        local vJam = Whip.voice('IsPlayerRadioJammed', id)
        if vJam == true then return true end
    end
    return false
end)

-- ─── Helpers ─────────────────────────────────────────────────────────────────
-- GetPlayerCoords returns a vector4, GetEntityCoords returns vector3, and door
-- rows are plain { x, y, z } tables. Normalising both operands to vector3 prevents
-- FiveM's "attempt to perform unsupported operation on a vector value" error.
local function toVec3(v)
    if not v or not v.x or not v.y or not v.z then return nil end
    return vector3(tonumber(v.x) + 0.0, tonumber(v.y) + 0.0, tonumber(v.z) + 0.0)
end

local function dist3D(a, b)
    local va, vb = toVec3(a), toVec3(b)
    if not va or not vb then return math.huge end
    return #(va - vb)
end

local function checkCooldown(source, tool)
    local now = os.time()
    cooldowns[source] = cooldowns[source] or {}
    local exp = cooldowns[source][tool] or 0
    if now < exp then
        local remaining = exp - now
        Whip.core:NotifyPlayer(source,
            ('VULTURE %s cooling down — %ds remaining.'):format(tool, remaining), 'error')
        return false
    end
    cooldowns[source][tool] = now + (Config.Cooldowns[tool] or 15)
    return true
end

local function requireItem(source)
    if not Whip.core:HasItem(source, 'whip_VULTURE', 1) then
        Whip.core:NotifyPlayer(source, 'You do not have the VULTURE.', 'error')
        return false
    end
    return true
end

-- ─── Helper: nearest whip_core door in 3D within range ───────────────────────
-- GetDoorsNearby measures flat (2D) and returns an unsorted list, so we compute
-- 3D distance here and return both the closest locked door and closest unlocked
-- door within `range`.
local function findNearestDoor(coords, range)
    local list = Whip.core:GetDoorsNearby(coords, range)
    if not list or #list == 0 then return nil, nil end

    local bestLocked, bestLockedDist = nil, range + 0.001
    local bestOpen,   bestOpenDist   = nil, range + 0.001

    for _, door in ipairs(list) do
        if door and door.doorId and door.x and door.y and door.z then
            local dist = dist3D(coords, door)
            if dist <= range then
                local locked = Whip.core:IsDoorLocked(door.doorId)
                if locked == true then
                    if dist < bestLockedDist then
                        bestLocked, bestLockedDist = door, dist
                    end
                elseif locked == false then
                    if dist < bestOpenDist then
                        bestOpen, bestOpenDist = door, dist
                    end
                end
            end
        end
    end

    return bestLocked, bestOpen
end

-- ─── Signal Scan ─────────────────────────────────────────────────────────────
-- Sweeps nearby whip_voice radio frequencies (without revealing player identities)
-- and nearby electronic door transponders.
local function signalScan(source, player)
    if not Whip.core:IsPlayerLoaded(source)    then return end
    if not requireItem(source)                 then return end
    if not checkCooldown(source, 'SignalScan') then return end

    local ok, why = Whip.core:SkillCheck(source, Config.Difficulty.SignalScan)
    if not ok then
        if why == 'busy' then
            cooldowns[source]['SignalScan'] = nil
            Whip.core:NotifyPlayer(source, 'Finish what you are doing first.', 'error')
        else
            Whip.core:NotifyPlayer(source, 'Scan interrupted.', 'error')
        end
        return
    end

    if not Whip.core:IsPlayerLoaded(source) or not requireItem(source) then return end

    local myPos = Whip.core:GetPlayerCoords(source)
    if not myPos then return end
    local myBucket  = GetPlayerRoutingBucket(source)
    local scanRange = Config.Range.SignalScan or 150.0
    local vs        = Whip.voiceSystem()
    local parts     = {}

    if vs then
        local freqs = {}
        local anyJammed = false
        for _, id in ipairs(GetPlayers()) do
            local vid = tonumber(id)
            if vid and GetPlayerRoutingBucket(vid) == myBucket and Whip.core:GetPlayer(vid) then
                local vPos = Whip.core:GetPlayerCoords(vid)
                if vPos and dist3D(vPos, myPos) <= scanRange then
                    local freq = Whip.voice('GetPlayerRadio', vid)
                    local isJam = (jammed[vid] ~= nil and os.time() < jammed[vid])
                               or (Whip.voice('IsPlayerRadioJammed', vid) == true)
                    if isJam then anyJammed = true end
                    if type(freq) == 'number' then
                        local entry = freqs[freq]
                        if not entry then
                            entry = { others = 0, selfOn = false, jammed = false }
                            freqs[freq] = entry
                        end
                        if vid == source then
                            entry.selfOn = true
                        else
                            entry.others = entry.others + 1
                        end
                        if isJam then entry.jammed = true end
                    end
                end
            end
        end

        local sorted = {}
        for f in pairs(freqs) do sorted[#sorted + 1] = f end
        table.sort(sorted)
        for _, f in ipairs(sorted) do
            local entry = freqs[f]
            local label = ('%d MHz'):format(f)
            if entry.others == 0 and entry.selfOn then
                label = label .. ' (own)'
            end
            if entry.jammed then
                label = label .. ' [JAMMED]'
            end
            parts[#parts + 1] = label
        end

        if anyJammed then
            parts[#parts + 1] = 'RF interference detected'
        end
    end

    local lockedDoor, openDoor = findNearestDoor(myPos, Config.Range.SubghzReplay)
    if lockedDoor then
        parts[#parts + 1] = 'Sub-GHz lock (locked)'
    elseif openDoor then
        parts[#parts + 1] = 'Sub-GHz lock (open)'
    end

    if #parts == 0 then
        if vs then
            parts[1] = ('No active radio carriers within %.0fm'):format(scanRange)
        else
            parts[1] = 'No active signals'
        end
    end

    local report = table.concat(parts, ' · ')
    Whip.core:NotifyPlayer(source, '📡 VULTURE scan: ' .. report, 'info')
    Whip.core:LogActivity(source, 'vulture_signal_scan', { detail = report })
end

-- ─── Door Hack ───────────────────────────────────────────────────────────────
-- Unlocks the nearest locked whip_core door (and its linked twin) within range
-- after passing the skill check.
local function doorHack(source, player)
    if not Whip.core:IsPlayerLoaded(source)  then return end
    if not requireItem(source)               then return end
    if not checkCooldown(source, 'DoorHack') then return end

    local coords = Whip.core:GetPlayerCoords(source)
    if not coords then
        cooldowns[source]['DoorHack'] = nil
        return
    end

    local door, unlockedDoor = findNearestDoor(coords, Config.Range.DoorHack)
    if not door then
        if unlockedDoor then
            Whip.core:NotifyPlayer(source, 'That door is already unlocked.', 'info')
        else
            Whip.core:NotifyPlayer(source, 'No electronic door in range.', 'error')
        end
        cooldowns[source]['DoorHack'] = nil   -- don't waste the cooldown
        return
    end

    -- Server-verified ring skill check (blocks until completed/failed/timed out)
    local ok, why = Whip.core:SkillCheck(source, Config.Difficulty.DoorHack)
    if not ok then
        if why == 'busy' then
            cooldowns[source]['DoorHack'] = nil
            Whip.core:NotifyPlayer(source, 'Finish what you are doing first.', 'error')
        else
            Whip.core:NotifyPlayer(source, 'Bypass failed.', 'error')
        end
        return
    end

    -- Re-validate after the skill check yield (player/door may have changed)
    if not Whip.core:IsPlayerLoaded(source) then return end
    if not requireItem(source) then return end

    local currentDoor = Whip.core:GetDoor(door.doorId)
    if not currentDoor then
        Whip.core:NotifyPlayer(source, 'That door is no longer there.', 'error')
        return
    end
    if not Whip.core:IsDoorLocked(door.doorId) then
        Whip.core:NotifyPlayer(source, 'That door is already unlocked.', 'info')
        return
    end

    local nowCoords = Whip.core:GetPlayerCoords(source)
    if not nowCoords or dist3D(nowCoords, currentDoor) > (Config.Range.DoorHack + 2.0) then
        Whip.core:NotifyPlayer(source, 'You moved too far from the door.', 'error')
        return
    end

    -- Unlocks the door (and its linkedDoorId twin) + updates all nearby clients
    local unlocked, unlockErr = Whip.core:SetDoorLocked(door.doorId, false)
    if not unlocked then
        Whip.core:NotifyPlayer(source, unlockErr or 'Door refused.', 'error')
        return
    end

    local label = currentDoor.label or ('Door #' .. door.doorId)
    Whip.core:NotifyPlayer(source, ('🔓 VULTURE: %s bypassed.'):format(label), 'success')
    Whip.core:LogActivity(source, 'vulture_door_hack', {
        detail = ('%s (#%d) at %.1f, %.1f, %.1f'):format(label, door.doorId, currentDoor.x, currentDoor.y, currentDoor.z),
    })
end

-- ─── NFC Clone ───────────────────────────────────────────────────────────────
-- "Clones" a nearby NPC's keycard — stores a tag on the player flag.
local function nfcClone(source, player, npcNetId)
    if not Whip.core:IsPlayerLoaded(source)  then return end
    if not requireItem(source)               then return end
    if not checkCooldown(source, 'NfcClone') then return end

    -- The client must pass a confirmed npcNetId (validated proximity check was done client-side;
    -- we re-validate coords server-side).
    if not npcNetId then
        Whip.core:NotifyPlayer(source, 'No NPC target.', 'error')
        cooldowns[source]['NfcClone'] = nil
        return
    end

    -- Re-validate the target on the server (never trust the client's claim).
    local npc = NetworkGetEntityFromNetworkId(npcNetId)
    if not npc or npc == 0 or not DoesEntityExist(npc)
       or GetEntityType(npc) ~= 1 or IsPedAPlayer(npc) then
        Whip.core:NotifyPlayer(source, 'No valid NFC target.', 'error')
        cooldowns[source]['NfcClone'] = nil
        return
    end
    local myCoords = Whip.core:GetPlayerCoords(source)
    local dist = myCoords and dist3D(GetEntityCoords(npc), myCoords) or math.huge
    if dist > (Config.Range.NfcClone + 2.0) then   -- +2m latency slack
        Whip.core:NotifyPlayer(source, 'Target moved out of NFC range.', 'error')
        cooldowns[source]['NfcClone'] = nil
        return
    end
    if (npcLockout[npcNetId] or 0) > os.time() then
        Whip.core:NotifyPlayer(source, 'That tag was already skimmed — nothing new to read.', 'error')
        cooldowns[source]['NfcClone'] = nil
        return
    end

    local ok, why = Whip.core:SkillCheck(source, Config.Difficulty.NfcClone)
    if not ok then
        if why == 'busy' then
            cooldowns[source]['NfcClone'] = nil
            Whip.core:NotifyPlayer(source, 'Finish what you are doing first.', 'error')
        else
            Whip.core:NotifyPlayer(source, 'Clone failed — NFC handshake rejected.', 'error')
        end
        return
    end

    if not Whip.core:IsPlayerLoaded(source) or not requireItem(source) then return end

    -- Store the tag on the character (survives relogs)
    local tag = ('TAG-%04X'):format(math.random(0, 0xFFFF))
    npcLockout[npcNetId] = os.time() + (Config.NpcReuseSeconds or 300)
    Whip.core:SetPlayerFlag(source, 'vulture_nfcTag', tag)
    Whip.core:NotifyPlayer(source, ('🏷 VULTURE: NFC tag cloned — %s stored.'):format(tag), 'success')
    Whip.core:LogActivity(source, 'vulture_nfc_clone', { detail = tag })
end

-- ─── Radio Jam ───────────────────────────────────────────────────────────────
-- Jams nearby players' radios server-side in whip_voice (plus IsJammed export).
local function radioJam(source, player)
    if not Whip.core:IsPlayerLoaded(source)  then return end
    if not requireItem(source)               then return end
    if not checkCooldown(source, 'RadioJam') then return end

    local ok, why = Whip.core:SkillCheck(source, Config.Difficulty.RadioJam)
    if not ok then
        if why == 'busy' then
            cooldowns[source]['RadioJam'] = nil
            Whip.core:NotifyPlayer(source, 'Finish what you are doing first.', 'error')
        else
            Whip.core:NotifyPlayer(source, 'Jam failed — frequency rejected.', 'error')
        end
        return
    end

    if not Whip.core:IsPlayerLoaded(source) or not requireItem(source) then return end

    local radius   = Config.Range.RadioJam
    local myPos    = Whip.core:GetPlayerCoords(source)
    local myBucket = GetPlayerRoutingBucket(source)
    if not myPos then return end

    -- Add stress to the jammer
    Whip.core:AddStat(source, 'stress', Config.JamStress, 'vulture:jam')

    local vs        = Whip.voiceSystem()
    local useVoice  = Config.VoiceJam ~= false and vs ~= false
    local jamExpiry = os.time() + Config.JamDuration
    local hit = 0

    for _, id in ipairs(GetPlayers()) do
        local vid = tonumber(id)
        if vid and vid ~= source and GetPlayerRoutingBucket(vid) == myBucket and Whip.core:GetPlayer(vid) then
            local vPos = Whip.core:GetPlayerCoords(vid)
            if vPos and dist3D(vPos, myPos) <= radius then
                hit = hit + 1
                jammed[vid] = jamExpiry
                local voiceHandled = false
                if useVoice then
                    local jOk = Whip.voice('SetPlayerRadioJammed', vid, true, Config.JamDuration)
                    voiceHandled = jOk == true
                end
                TriggerClientEvent('whip_vulture:jammed', vid, Config.JamDuration, voiceHandled)
            end
        end
    end

    Whip.core:NotifyPlayer(source,
        ('📶✖ VULTURE: jamming %d players for %ds.'):format(hit, Config.JamDuration),
        'success')
    Whip.core:LogActivity(source, 'vulture_radio_jam', {
        detail = ('radius %.0fm, %d victims, %ds'):format(radius, hit, Config.JamDuration),
    })
end

-- ─── Sub-GHz Replay ──────────────────────────────────────────────────────────
-- Replays the last captured NFC tag to trigger a nearby gate / door.
local function subghzReplay(source, player)
    if not Whip.core:IsPlayerLoaded(source)      then return end
    if not requireItem(source)                   then return end
    if not checkCooldown(source, 'SubghzReplay') then return end

    local tag = Whip.core:GetPlayerFlag(source, 'vulture_nfcTag')
    if not tag then
        Whip.core:NotifyPlayer(source,
            'VULTURE: no signal captured. Use NFC Clone first.', 'error')
        cooldowns[source]['SubghzReplay'] = nil
        return
    end

    local ok, why = Whip.core:SkillCheck(source, Config.Difficulty.SubghzReplay)
    if not ok then
        if why == 'busy' then
            cooldowns[source]['SubghzReplay'] = nil
            Whip.core:NotifyPlayer(source, 'Finish what you are doing first.', 'error')
        else
            Whip.core:NotifyPlayer(source, 'Replay rejected.', 'error')
        end
        return
    end

    if not Whip.core:IsPlayerLoaded(source) or not requireItem(source) then return end

    local coords = Whip.core:GetPlayerCoords(source)
    if not coords then return end

    local door = findNearestDoor(coords, Config.Range.SubghzReplay)
    if door then
        local unlocked = Whip.core:SetDoorLocked(door.doorId, false)
        if unlocked then
            local label = door.label or ('Door #' .. door.doorId)
            Whip.core:NotifyPlayer(source,
                ('📡 VULTURE: replayed %s — %s opened.'):format(tag, label), 'success')
        else
            Whip.core:NotifyPlayer(source,
                ('📡 VULTURE: replayed %s — door refused.'):format(tag), 'error')
        end
    else
        Whip.core:NotifyPlayer(source,
            ('📡 VULTURE: replayed %s — no locked door nearby.'):format(tag), 'info')
    end

    Whip.core:LogActivity(source, 'vulture_subghz_replay', { detail = tag })
end

-- ─── Register SecureEvents ────────────────────────────────────────────────────
-- Short anti-spam rateLimit here; actual gameplay cooldowns live in Config.Cooldowns
-- so failed target checks (out of range, no door) don't lock the player out.
Whip.register(function()
    Whip.core:SecureEvent('whip_vulture:signalScan',   { rateLimit = 1000 }, signalScan)
    Whip.core:SecureEvent('whip_vulture:doorHack',     { rateLimit = 1000 }, doorHack)
    Whip.core:SecureEvent('whip_vulture:nfcClone',     { rateLimit = 1000,
        params = { {'npcNetId', 'id'} } }, nfcClone)
    Whip.core:SecureEvent('whip_vulture:radioJam',     { rateLimit = 1500 }, radioJam)
    Whip.core:SecureEvent('whip_vulture:subghzReplay', { rateLimit = 1000 }, subghzReplay)
end)

-- Clean up cooldowns and local jam state when a player drops or logs out
AddEventHandler('whip_core:player:logout', function(e)
    if type(e) == 'table' and e.source then
        cooldowns[e.source] = nil
        jammed[e.source]    = nil
    end
end)

AddEventHandler('playerDropped', function()
    cooldowns[source] = nil
    jammed[source]    = nil
end)
