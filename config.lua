Config = Config or {}

-- ─── Tool cooldowns (seconds) ────────────────────────────────────────────────
Config.Cooldowns = {
    SignalScan   = 12,   -- passive RF environment sweep
    DoorHack     = 20,   -- electronic door / lock override
    NfcClone     = 30,   -- clone a nearby NPC's keycard
    RadioJam     = 45,   -- jam radio comms in an area (affects cop dispatch)
    SubghzReplay = 15,   -- replay a captured sub-GHz signal (gates, garages)
}

-- ─── Skill-check difficulties ────────────────────────────────────────────────
Config.Difficulty = {
    SignalScan   = 'easy',
    DoorHack     = 'easy',
    NfcClone     = 'easy',
    RadioJam     = 'easy',
    SubghzReplay = 'easy',
}

-- ─── Use ranges (metres) ─────────────────────────────────────────────────────
Config.Range = {
    SignalScan   = 150.0,  -- radius to detect active whip_voice radio frequencies
    DoorHack     = 3.0,
    NfcClone     = 2.5,
    RadioJam     = 50.0,   -- jamming radius
    SubghzReplay = 10.0,
}

-- ─── Radio-jam duration (seconds) ────────────────────────────────────────────
Config.JamDuration = 30

-- ─── Item weight (kg) ────────────────────────────────────────────────────────
Config.Weight = 0.3

-- ─── Stat drain when jamming (heat / stress points) ─────────────────────────
Config.JamStress = 5

-- ─── NFC Clone: how long (seconds) the same NPC can't be skimmed again ──────
Config.NpcReuseSeconds = 300

-- ─── Voice system integration (whip_voice) ───────────────────────────────────
-- When true and whip_voice (or another WHIP voice system) is running, Radio Jam
-- disables nearby targets' radios server-side via Whip.voice('SetPlayerRadioJammed').
Config.VoiceJam = true

-- Legacy fallback only used when no WHIP voice system is running and pma-voice is started.
Config.PmaVoiceJam = false
