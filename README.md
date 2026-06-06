# TBT Interval Timer

An ad-free iPhone interval timer for workouts, HIIT, stretching, and repeated routines.

## Features

- Custom warm-up, work, and rest durations
- Custom number of sets
- Clear warm up, work, rest, and finished phases
- Circular progress display
- Total workout time display
- Sound and vibration toggles
- Screen stays awake while the timer is running
- App Store support and privacy pages in `docs/`

## App Store Pages

This repository follows the same GitHub Pages structure as Body Ops.

- `docs/index.html`
- `docs/support.html`
- `docs/privacy.html`
- `docs/styles.css`

GitHub Pages should be configured with:

- Source: Deploy from a branch
- Branch: `main`
- Folder: `/docs`

Expected URLs:

- `https://planethunter555.github.io/TabataTimer/support.html`
- `https://planethunter555.github.io/TabataTimer/privacy.html`

## Requirements

- iOS 14.0+
- Xcode
- Swift 5

## Development

Open `TabataTimer.xcodeproj` in Xcode, then build and run on an iPhone or simulator.

The app icon assets are generated from `tools/rebuild_app_icons.py`.
