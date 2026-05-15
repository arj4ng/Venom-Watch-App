# Venom Watch App

Custom Garmin Connect IQ watch app for **Garmin fēnix 5**, designed as an analog-style e-bike companion dashboard.

## App Icon

![Venom Watch App Icon](docs/assets/app-icon.png)

## Story

This app was built to match a custom-made e-bike setup:
- analog speedometer look and feel on the watch
- quick view of speed, battery estimate, odometer, and expected range
- manual controls for battery/odometer values
- configurable speed alerts and demo mode

## Highlights

- Analog speedometer page (0–dial max) with:
  - needle + center hub
  - custom tick/marker styling
  - live GPS speed in km/h
  - time display
  - GPS status overlay and state-based center color
- Battery gauge page:
  - manual battery percentage editing
  - analog needle and arc gauge
  - elapsed time since last battery set
- Odometer gauge page:
  - manual odometer editing
  - start date support
- Expected range page:
  - dynamic range estimate from battery %, battery aging model, and odometer cap
  - efficient / normal / aggressive rows
- Settings system (native Menu2, category folders):
  - Gauge, Battery, Alert, App categories
  - picker-driven numeric options
  - alert-dependent settings hidden when speed limit is off

## Implemented Features

- GPS speed tracking (`Positioning` permission)
- Overspeed alert logic:
  - threshold
  - cooldown
  - repeat interval and enable/disable
  - vibration + tone controls
- Demo mode simulation for speedometer testing
- Persistent settings and runtime values:
  - battery percent
  - battery set time
  - odometer km
  - odometer cap
  - speed/alert settings
  - odometer start date

## Tech Stack

- Monkey C / Connect IQ Watch App
- Target product: `fenix5`
- Minimum API level: `3.0.0`

## Repository Layout

- `source/VenomApp.mc` app state, GPS logic, settings, persistence
- `source/VenomView.mc` rendering and page UI
- `source/VenomDelegate.mc` hardware button behavior
- `source/VenomSettingsMenuDelegate.mc` root settings menu input
- `source/VenomSettingsSubMenuDelegate.mc` category submenu input
- `source/VenomSettingPickerDelegate.mc` value picker menu input
- `resources/drawables/` icons and UI images
- `resources/fonts/` bitmap fonts
- `manifest.xml` app config, product target, permissions

## Build

```bash
monkeyc -f monkey.jungle -o /tmp/Venom.prg -y /path/to/developer_key.der -d fenix5
```

## Run (Simulator)

```bash
"/Users/<you>/Library/Application Support/Garmin/ConnectIQ/Sdks/<sdk>/bin/ConnectIQ.app/Contents/MacOS/simulator"
monkeydo /tmp/Venom.prg fenix5
```

## One-Command Restart + Build + Push (example)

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

## Notes

- Built and tuned specifically around fēnix 5 constraints.
- UI/feature behavior is optimized for button navigation and round display layout.
