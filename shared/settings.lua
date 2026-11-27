-- shared/settings.lua
-- Exposes Config keys as a /whip → Settings page so admins can tune values
-- without editing config.lua on disk.  Loaded after config.lua (see fxmanifest).

Whip.configPage({ label = 'Vulture Device', groups = {

    { label = 'Cooldowns (seconds)', settings = {
        { key = 'Cooldowns.SignalScan',   type = 'int', min = 0, max = 120, unit = 's', label = 'Signal Scan' },
        { key = 'Cooldowns.DoorHack',     type = 'int', min = 0, max = 300, unit = 's', label = 'Door Hack' },
        { key = 'Cooldowns.NfcClone',     type = 'int', min = 0, max = 300, unit = 's', label = 'NFC Clone' },
        { key = 'Cooldowns.RadioJam',     type = 'int', min = 0, max = 600, unit = 's', label = 'Radio Jam' },
        { key = 'Cooldowns.SubghzReplay', type = 'int', min = 0, max = 120, unit = 's', label = 'Sub-GHz Replay' },
    } },

    { label = 'Skill Check Difficulty', settings = {
        { key = 'Difficulty.SignalScan',   type = 'enum',
          options = { { value = 'easy', label = 'Easy' }, { value = 'medium', label = 'Medium' }, { value = 'hard', label = 'Hard' } },
          label = 'Signal Scan' },
        { key = 'Difficulty.DoorHack',     type = 'enum',
          options = { { value = 'easy', label = 'Easy' }, { value = 'medium', label = 'Medium' }, { value = 'hard', label = 'Hard' } },
          label = 'Door Hack' },
        { key = 'Difficulty.NfcClone',     type = 'enum',
          options = { { value = 'easy', label = 'Easy' }, { value = 'medium', label = 'Medium' }, { value = 'hard', label = 'Hard' } },
          label = 'NFC Clone' },
        { key = 'Difficulty.RadioJam',     type = 'enum',
          options = { { value = 'easy', label = 'Easy' }, { value = 'medium', label = 'Medium' }, { value = 'hard', label = 'Hard' } },
          label = 'Radio Jam' },
        { key = 'Difficulty.SubghzReplay', type = 'enum',
          options = { { value = 'easy', label = 'Easy' }, { value = 'medium', label = 'Medium' }, { value = 'hard', label = 'Hard' } },
          label = 'Sub-GHz Replay' },
    } },

    { label = 'Ranges & Durations', settings = {
        { key = 'Range.SignalScan',   type = 'number', min = 10.0, max = 500.0, unit = 'm', label = 'Signal Scan range' },
        { key = 'Range.DoorHack',     type = 'number', min = 1.0, max = 10.0, unit = 'm', label = 'Door Hack range' },
        { key = 'Range.NfcClone',     type = 'number', min = 1.0, max = 10.0, unit = 'm', label = 'NFC Clone range' },
        { key = 'Range.RadioJam',     type = 'number', min = 5.0, max = 200.0, unit = 'm', label = 'Radio Jam radius' },
        { key = 'Range.SubghzReplay', type = 'number', min = 1.0, max = 30.0, unit = 'm', label = 'Sub-GHz Replay range' },
        { key = 'JamDuration',        type = 'int',    min = 5, max = 120, unit = 's', label = 'Jam duration' },
        { key = 'JamStress',          type = 'int',    min = 0, max = 50, label = 'Stress added when jamming' },
        { key = 'NpcReuseSeconds',    type = 'int',    min = 0, max = 3600, unit = 's', label = 'Same-NPC clone lockout' },
    } },

} })
