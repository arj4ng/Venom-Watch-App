<div align="center">
  <img src="docs/assets/app-icon.png" alt="Venom Watch App Icon" width="120" />
  <h1>Venom Watch App</h1>
  <p><b>An analog-style e-bike dashboard for Garmin fēnix 5</b></p>
  <p>
    <img alt="Platform" src="https://img.shields.io/badge/Platform-Garmin%20Connect%20IQ-007CC3">
    <img alt="Device" src="https://img.shields.io/badge/Target-f%C4%93nix%205-1f2937">
    <img alt="App Type" src="https://img.shields.io/badge/App%20Type-watch--app-0f766e">
    <img alt="License" src="https://img.shields.io/badge/License-MIT-green">
  </p>
</div>

---

## Why I Built This
I wanted my fēnix 5 to feel like a real part of my custom e-bike setup.
Not just another data screen, but a dashboard with an analog speedometer style that matches the bike vibe while still giving me practical ride info.

## What It Does
<table>
  <tr>
    <td width="50%" valign="top">
      <h3>🏁 Speed Page</h3>
      <ul>
        <li>Analog needle speedometer (GPS-based)</li>
        <li>Configurable dial max (30/60/120/240)</li>
        <li>Live km/h + time display</li>
        <li>GPS status overlay + center status indicator</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>🔋 Battery Page</h3>
      <ul>
        <li>Manual battery percentage logging</li>
        <li>Analog-style battery gauge + needle</li>
        <li>Elapsed time since last set</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🧭 Odometer Page</h3>
      <ul>
        <li>Manual odometer update (edit mode)</li>
        <li>Gauge-style visualization</li>
        <li>Configurable start date</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>📈 Range Page</h3>
      <ul>
        <li>Expected range in 3 ride styles</li>
        <li>Uses battery %, odometer aging model, and odometer cap</li>
        <li>Efficient / Normal / Aggressive outputs</li>
      </ul>
    </td>
  </tr>
</table>

## Settings (Native Menu2)
The app uses categorized native Garmin-style settings folders:
- **Gauge**: Dial Max, Odo Cap
- **Battery**: Start Date
- **Alert**: Speed Limit, sound/vibe, cooldown, repeat options
- **App**: Demo Mode

When speed limit is set to **Off**, dependent alert options are hidden from the menu.

## Alerts & Feedback
- Speed limit alert with cooldown + repeat behavior
- Tone and vibration controls
- GPS state transitions: searching / connected / lost

## Demo Mode
A built-in demo mode simulates realistic speed movement so you can test UI and behavior without riding.

## Tech Notes
- **Connect IQ watch-app**
- **Target product:** `fenix5`
- **Minimum API level:** `3.0.0`
- **Permission:** `Positioning`

---

## Build
```bash
monkeyc -f monkey.jungle -o /tmp/Venom.prg -y /path/to/developer_key.der -d fenix5
```

## Run in Simulator
```bash
"/Users/<you>/Library/Application Support/Garmin/ConnectIQ/Sdks/<sdk>/bin/ConnectIQ.app/Contents/MacOS/simulator"
monkeydo /tmp/Venom.prg fenix5
```

## One-Command Restart + Build + Push (Example)
```bash
PROJ="/absolute/path/to/Venom"
SIM="/Users/<you>/Library/Application Support/Garmin/ConnectIQ/Sdks/<sdk>/bin/ConnectIQ.app/Contents/MacOS/simulator"
KEY="/absolute/path/to/developer_key.der"
pkill -f "ConnectIQ.app/Contents/MacOS/simulator" >/dev/null 2>&1
nohup "$SIM" >/tmp/connectiq-sim.log 2>&1 & disown
sleep 3
monkeyc -f "$PROJ/monkey.jungle" -o /tmp/Venom.prg -y "$KEY" -d fenix5
nohup monkeydo /tmp/Venom.prg fenix5 >/tmp/monkeydo.log 2>&1 & disown
```

---

## Project Structure
- `source/VenomApp.mc` app logic, state, GPS handling, settings flow
- `source/VenomView.mc` UI rendering for all pages
- `source/VenomDelegate.mc` button navigation/actions
- `source/VenomSettingsMenuDelegate.mc` root settings menu delegate
- `source/VenomSettingsSubMenuDelegate.mc` settings category submenu delegate
- `source/VenomSettingPickerDelegate.mc` numeric picker selection delegate
- `resources/` drawables, fonts, strings, layouts

---

## License
MIT — see [`LICENSE`](LICENSE).
