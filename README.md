# Caffeine

macOS menu bar app that prevents your MacBook from sleeping.

## Features

- **One-click toggle** — enable/disable sleep prevention from the menu bar
- **Duration timer** — 5m, 10m, 30m, 1h, 2h, or indefinitely
- **Lid sleep prevention** — optionally prevent sleep even when the lid is closed
- **Battery-aware auto-off** — automatically disable when switching to battery power
- **Battery threshold** — set a minimum charge percentage for auto-off
- **Persistent settings** — all preferences saved across restarts

## Requirements

- macOS 13.0+
- Apple Silicon or Intel

## Build & Run

```bash
make          # build
make run      # build and launch
make install  # install to /Applications
make clean    # clean build artifacts
```

## How It Works

Uses macOS IOKit power assertions:

- `PreventUserIdleDisplaySleep` — prevents idle display and system sleep
- `PreventSystemSleep` — prevents all system sleep including lid close

Battery monitoring via `IOPSCopyPowerSourcesInfo`.

## License

MIT
