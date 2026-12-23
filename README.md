# NivorynX
Your Apps, Your Space.

## Status: Phases 1 and 2 (not yet compiled or tested on a Mac)
Menu bar agent, drawer window, application discovery, paged grid, layout presets and settings, keyboard navigation, double-click launch.

## Build
Needs macOS 14+ and Command Line Tools with Swift 6 (`xcode-select --install`).

    ./Scripts/build.sh
    open dist/NivorynX.app

## Check
- `dist/NivorynX.app/Contents/MacOS/NivorynX --list` prints Safari, Apple apps and third-party apps once each.
- No Dock icon; the menu bar icon opens the drawer on the display under the pointer.
- Escape or clicking another display closes it. Double-click launches an app.
- Install or remove an app, reopen the drawer, and the list updates.

## Uninstall
Quit from the menu bar, then delete NivorynX.app.

## Permissions and privacy
Phase 1 requests no permissions and makes no network requests.

## Remaining
Phases: 3 search, folders, hiding · 4 shortcut and hot corners ·
5 gesture feasibility · 6 settings and persistence · 7 tests, icon, signing, DMG

## Grid checks
    dist/NivorynX.app/Contents/MacOS/NivorynX --selftest
