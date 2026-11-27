# whip_vulture

[![whip_vulture banner](docs/images/vulture-banner.png)](docs/images/vulture-banner.png)

A handheld RF multi-tool item (**VULTURE**, `v1.0.6`) for [WHIP](https://github.com/WHIPFX/txAdmin-recipe) built on [whip_core](https://github.com/WHIPFX/whip_core) with native [whip_voice](https://github.com/WHIPFX/whip_voice) radio integration. Everything it does is fictional roleplay gameplay (server-verified skill checks, [whip_core](https://github.com/WHIPFX/whip_core) door states, and server-side radio rules) — it has no real-world radio, NFC, or hacking functionality.

---

## Screenshots

| Preview | View | URL |
| --- | --- | --- |
| [![VULTURE Overview](docs/images/vulture-banner.png)](docs/images/vulture-banner.png) | **Hero Overview** — inventory item artwork & handheld NUI | [`docs/images/vulture-banner.png`](docs/images/vulture-banner.png) |
| [![VULTURE NUI Menu](docs/images/vulture-menu.png)](docs/images/vulture-menu.png) | **Device NUI (`fw 1.0.6`)** — LCD screen & D-pad controls | [`docs/images/vulture-menu.png`](docs/images/vulture-menu.png) |
| [![VULTURE Tool States](docs/images/vulture-states.png)](docs/images/vulture-states.png) | **Tool States** — Door Hack, Radio Jam (`BUSY`), Sub-GHz Replay | [`docs/images/vulture-states.png`](docs/images/vulture-states.png) |
| [![VULTURE Item Icon](html/img/items/whip_VULTURE.png)](html/img/items/whip_VULTURE.png) | **Inventory Icon** — 512 × 512 transparent PNG | [`html/img/items/whip_VULTURE.png`](html/img/items/whip_VULTURE.png) |

---

## Features

- **Signal Scan (`150 m`).** Sweeps nearby [`whip_voice`](https://github.com/WHIPFX/whip_voice) radio frequencies (in MHz, without leaking player IDs or names), detects RF jamming interference, and checks for nearby electronic Sub-GHz door locks.
- **Door Hack (`3 m`).** Runs a server-verified skill check and unlocks the nearest locked [`whip_core`](https://github.com/WHIPFX/whip_core) door (and any linked twin door).
- **NFC Clone (`2.5 m`).** Skims the nearest living on-foot NPC within range and stores a persistent cloned tag (`TAG-XXXX`) on the character, with a per-NPC reuse lockout (`300 s` default).
- **Radio Jam (`50 m`).** Suppresses nearby players' [`whip_voice`](https://github.com/WHIPFX/whip_voice) radios server-side (`SetPlayerRadioJammed`) — cutting off radio TX/RX, speaker-mode output, and 3D walkie signal/PTT — while exposing `exports.whip_vulture:IsJammed(serverId)` for dispatch or other scripts.
- **Sub-GHz Replay (`10 m`).** Replays the stored cloned NFC tag to unlock a nearby locked [`whip_core`](https://github.com/WHIPFX/whip_core) door or gate.
- **World Hints.** Shows contextual prompts while `whip_VULTURE` is your held item and a locked door or NPC is in range.
- **Server-Authoritative.** Every tool validates item ownership, cooldowns, routing buckets, 3D distances, and entity existence on the server via `SecureEvent`.

---

## Requirements

- [`whip_core`](https://github.com/WHIPFX/whip_core) (`whip_requires '1.0'`).
- Optional (recommended): [`whip_voice`](https://github.com/WHIPFX/whip_voice) for **Signal Scan** radio frequency detection and server-authoritative **Radio Jam**.

---

## Installation

1. Drop the `whip_vulture` folder into your server's `resources` directory.
2. In `server.cfg`, **after** `ensure whip_core` (and `ensure whip_voice` if installed), add:

```cfg
ensure whip_vulture
```

3. Restart the server (or run `refresh` followed by `ensure whip_vulture`).
4. Give yourself the device using `givevulture` in the server console or `/givevulture [id]` in game (requires developer permission).

---

## For players

### Opening & controls

- Open your inventory (**F2**) and press **Use** on **VULTURE** (`whip_VULTURE`), press **F6** (rebindable in **Settings > Key Bindings > FiveM**), or type `/vulture` while carrying the item.
- Right-click **VULTURE** in your inventory → **Inspect VULTURE** to see the currently stored NFC tag.
- While holding **VULTURE** as your equipped item, an on-screen hint tells you when a locked electronic door or skimmable NPC is in range.

| Input | Action |
| --- | --- |
| **W / S** or **↑ / ↓** (or mouse hover) | Select tool |
| **Enter**, **OK** button, or click row | Run selected tool |
| **Esc**, **BACK**, **✕**, or controller **B** | Close device |

### Tools

| Tool | What it does | Range | Cooldown |
| --- | --- | --- | --- |
| 📡 **Signal Scan** | Sweeps nearby `whip_voice` frequencies (MHz), RF interference, and Sub-GHz locks | `150 m` | `12 s` |
| 🔓 **Door Hack** | Skill check, then unlocks the nearest locked `whip_core` door (and linked twin) | `3 m` | `20 s` |
| 🏷 **NFC Clone** | Skims the nearest on-foot NPC within range and stores `TAG-XXXX` on your character | `2.5 m` | `30 s` |
| 📶 **Radio Jam** | Server-authoritative `whip_voice` radio suppression (`30 s` duration, `+5` jammer stress) | `50 m` | `45 s` |
| 🔁 **Sub-GHz Replay** | Replays your stored NFC tag to open a nearby locked `whip_core` door/gate | `10 m` | `15 s` |

**Typical workflow:** **NFC Clone** an on-foot NPC → walk up to a locked gate or door → run **Sub-GHz Replay** (or use **Door Hack** directly at close range).

---

## Configuration

- **Live in-game settings:** Open `/whip` → **Settings** → **Vulture Device** ([`shared/settings.lua`](shared/settings.lua)) to tune cooldowns, skill check difficulty (`easy` / `medium` / `hard`), ranges, jam duration, stress, and same-NPC clone lockout without restarting.
- **Defaults on disk:** Edit [`config.lua`](config.lua).

| Key | Default | Description |
| --- | --- | --- |
| `Config.Cooldowns` | `12s`–`45s` | Per-tool cooldown in seconds (`SignalScan`, `DoorHack`, `NfcClone`, `RadioJam`, `SubghzReplay`) |
| `Config.Difficulty` | `'easy'` | `whip_core:SkillCheck` difficulty for each tool (`easy`, `medium`, `hard`) |
| `Config.Range.SignalScan` | `150.0` | Radius (m) to detect active `whip_voice` radio carriers |
| `Config.Range.DoorHack` | `3.0` | Max 3D distance (m) to bypass a locked door |
| `Config.Range.NfcClone` | `2.5` | Max distance (m) to clone an on-foot NPC's tag |
| `Config.Range.RadioJam` | `50.0` | Radius (m) to jam nearby players' radios |
| `Config.Range.SubghzReplay` | `10.0` | Radius (m) to replay a cloned tag at a locked door |
| `Config.JamDuration` | `30` | Duration (seconds) that jammed players' radios stay cut off |
| `Config.JamStress` | `5` | Stress added to the player using Radio Jam |
| `Config.NpcReuseSeconds` | `300` | Seconds before the same NPC can be NFC-cloned again |
| `Config.VoiceJam` | `true` | Uses `whip_voice` server-side radio jamming when a WHIP voice system is running |
| `Config.PmaVoiceJam` | `false` | Legacy client-side `pma-voice` fallback when no WHIP voice system is running |

---

## Admin commands

| Command | Scope | Description |
| --- | --- | --- |
| `givevulture [id]` | Server console / In-game (`dev = true`) | Gives `whip_VULTURE` (`×1`) to yourself or target server ID |

All tool uses and admin grants are logged via `Whip.core:LogActivity` (`vulture_signal_scan`, `vulture_door_hack`, `vulture_nfc_clone`, `vulture_radio_jam`, `vulture_subghz_replay`, `vulture_given`).

---

## For developers

- **Server export (`IsJammed`):**

```lua
local isJammed = exports.whip_vulture:IsJammed(serverId) -- boolean
```

Checks both `whip_vulture`'s local jam timer and [`whip_voice`](https://github.com/WHIPFX/whip_voice)'s `IsPlayerRadioJammed(serverId)` export.

- **Key resource files:**
  - Manifest: [`fxmanifest.lua`](fxmanifest.lua)
  - Config & Settings: [`config.lua`](config.lua) · [`shared/settings.lua`](shared/settings.lua)
  - Server logic: [`server/items.lua`](server/items.lua) · [`server/tools.lua`](server/tools.lua) · [`server/admin.lua`](server/admin.lua)
  - Client & NUI: [`client/hud.lua`](client/hud.lua) · [`client/tools.lua`](client/tools.lua) · [`html/index.html`](html/index.html)

- **`whip_voice` integration details:** Uses `Whip.voice('GetPlayerRadio', src)`, `Whip.voice('IsPlayerRadioJammed', src)`, and `Whip.voice('SetPlayerRadioJammed', src, true, Config.JamDuration)` (documented in `whip_voice/docs/LINES.md`).

---

## Changelog

### v1.0.6
- Integrated with **`whip_voice`**: **Signal Scan** sweeps nearby MHz channels without revealing player identities, **Radio Jam** calls `Whip.voice('SetPlayerRadioJammed', ...)` server-side, and `IsJammed` checks `whip_voice` state (`Config.VoiceJam = true`, `Config.PmaVoiceJam = false`).
- Fixed 3D coordinate arithmetic crashes (`attempt to perform unsupported operation on a vector value`) across `doorHack`, `nfcClone`, `signalScan`, `radioJam`, and `subghzReplay` (`GetPlayerCoords` `vector4` normalized to `vector3`).
- Lowered `SecureEvent` transport anti-spam `rateLimit` to `1000`–`1500 ms` so failed range/target checks no longer lock players out under `whip_core:secure`.
- Added `Range.SignalScan` to [`shared/settings.lua`](shared/settings.lua) and `whip_core:player:logout` state cleanup in [`server/tools.lua`](server/tools.lua).
- Updated inventory artwork (`html/img/items/whip_VULTURE.png`, 512 × 512 transparent PNG) and added README screenshots.

### v1.0.5
- Using the VULTURE no longer consumes the item (use handler returns `false`, with a safety net if the core removes one).

### v1.0.4
- Registered item with `usable = true` and `desc` for the inventory **Use** button, prefixed `SecureEvent` names with `whip_vulture:` and `params`, and stored cloned NFC tags on character flags.

### v1.0.3
- Added `/vulture` command and rebindable **F6** keybind.

### v1.0.2
- Fixed `/whip` Settings enum options to use `{ value, label }` tables.

### v1.0.1
- Fixed NUI close/BACK/✕ handlers, stabilized hover selection, replaced `GetClosestPed` with `CPed` pool + server NPC re-validation, added per-NPC lockout, excluded self from Radio Jam, and reduced client hint loop polling to `250 ms`.

---

## Content / licensing note

Original code and art only; no Rockstar assets, dialogue, logos, or voice lines, and non-commercial. Rockstar's mod guidelines limit multiplayer modding to its Creator Platform or direct licensing, so check the guidelines and Terms of Service for your own server's situation — this README is not legal advice and does not claim Rockstar approval. Do not use Rockstar branding to suggest endorsement, and do not ship third-party device branding or logos in the art or UI.
