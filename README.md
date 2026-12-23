<h1 align="center">
  <br>
  <!-- Add your logo here, for example: -->
  <a href="https://github.com/ShaviRajapaksha/NivorynX"><img src="assets/NivorynX.png" alt="NivorynX macOS App Drawer" width="150"></a>
  <br>
  NivorynX
  <br>
</h1>

<p align="center">
  <strong>**Your Apps, Your Space.** A customizable app drawer for macOS, built with Swift, SwiftUI and AppKit.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14%2B-yellow?logo=apple&logoColor=white" alt="macOS 14 later" />
  <img src="https://img.shields.io/badge/Swift-6%2B-F05138?logo=swift&logoColor=white" alt="Swift 5.9+" />
  <img src="https://img.shields.io/badge/SwiftUI%20%2B%20AppKit-native-0A84FF" alt="Native SwiftUI and AppKit" />
  <img src="https://img.shields.io/badge/network-none-30D158" alt="Zero network connections" />
</p>

NivorynX is a customizable app drawer for macOS that lets you search, organize and launch your apps from one clean, translucent window. Group apps into folders, hide the ones you don't want to see without uninstalling them, and open the drawer with a keyboard shortcut or hot corner.

<img width="1280" height="800" alt="IMAGE 2026-12-23 23_42_45" src="https://github.com/user-attachments/assets/343f94e0-19c7-4ae7-b80d-9dda669059d2" />

## Features
- Translucent drawer with search, categories, suggested apps and a vertically scrolling grid
- Folders, drag to rearrange, sort by name, custom order or date added
- Hide apps from NivorynX only, and give them custom display names
- Open with **Option + Space**, a hot corner (bottom-left by default) or the menu bar icon
- Adjustable columns, icon and label size, drawer size and blur
- Zoom, Pop, Bounce or Spin launch animations
- Optional start at login and Dock icon

## Requirements
- macOS 14 or later
- Swift 6 via Apple's Command Line Tools (`xcode-select --install`)

## Install from source
```bash
./Scripts/build.sh                 # creates dist/NivorynX.app and dist/NivorynX.dmg
open dist/NivorynX.dmg             # drag NivorynX into Applications
```
NivorynX runs in the menu bar, so no Dock icon appears by default.

## Using it
| Action | How |
|---|---|
| Open or close | Option + Space, hot corner or menu bar icon |
| Search | Start typing, then press Return |
| Hide, rename or file an app | Right-click it |
| Add to a folder | Drag it onto the folder |
| Rearrange | Drag one app onto another |
| Restore a hidden app | **•••** → Hidden applications |
| Settings | **•••** → Settings… |

Hiding an app only removes it from NivorynX. It stays installed and visible in Finder and Spotlight.

## Privacy
NivorynX has no networking code or analytics. Settings and recently opened apps are stored unencrypted on your Mac. It is designed not to need Accessibility or administrator access.

## Checks
```bash
dist/NivorynX.app/Contents/MacOS/NivorynX --selftest   # duplicate and scan-order check
dist/NivorynX.app/Contents/MacOS/NivorynX --list       # list discovered apps
```

## Uninstall
Turn off Start at login, quit NivorynX, delete it from Applications, then run `defaults delete com.nivoryn.desktop`.

## Project layout
`Sources/NivorynX/` holds `App`, `Activation`, `Discovery`, `Library` and `Views`. `Scripts/` holds the build, icon and DMG scripts.

## Known limitations
- No four-finger pinch gesture
- Performance has not been measured
- Automated testing is minimal

## Disclaimer
NivorynX is an independent project, not affiliated with or endorsed by Apple. macOS is a trademark of Apple Inc.
# NivorynX

**Your Apps, Your Space.** A customizable app drawer for macOS, built with Swift, SwiftUI and AppKit.

> **Status:** early development. This code has not yet been verified by a build or test on a Mac.

## Features
- Translucent drawer with search, categories, suggested apps and a vertically scrolling grid
- Folders, drag to rearrange, sort by name, custom order or date added
- Hide apps from NivorynX only, and give them custom display names
- Open with **Option + Space**, a hot corner (bottom-left by default) or the menu bar icon
- Adjustable columns, icon and label size, drawer size and blur
- Zoom, Pop, Bounce or Spin launch animations
- Optional start at login and Dock icon

## Requirements
- macOS 14 or later
- Swift 6 via Apple's Command Line Tools (`xcode-select --install`)

## Install from source
```bash
./Scripts/build.sh                 # creates dist/NivorynX.app and dist/NivorynX.dmg
open dist/NivorynX.dmg             # drag NivorynX into Applications
```
NivorynX runs in the menu bar, so no Dock icon appears by default.

## Using it
| Action | How |
|---|---|
| Open or close | Option + Space, hot corner or menu bar icon |
| Search | Start typing, then press Return |
| Hide, rename or file an app | Right-click it |
| Add to a folder | Drag it onto the folder |
| Rearrange | Drag one app onto another |
| Restore a hidden app | **•••** → Hidden applications |
| Settings | **•••** → Settings… |

Hiding an app only removes it from NivorynX. It stays installed and visible in Finder and Spotlight.

## Privacy
NivorynX has no networking code or analytics. Settings and recently opened apps are stored unencrypted on your Mac. It is designed not to need Accessibility or administrator access.

## Checks
```bash
dist/NivorynX.app/Contents/MacOS/NivorynX --selftest   # duplicate and scan-order check
dist/NivorynX.app/Contents/MacOS/NivorynX --list       # list discovered apps
```

## Uninstall
Turn off Start at login, quit NivorynX, delete it from Applications, then run `defaults delete com.nivoryn.desktop`.

## Project layout
`Sources/NivorynX/` holds `App`, `Activation`, `Discovery`, `Library` and `Views`. `Scripts/` holds the build, icon and DMG scripts.

## Known limitations
- No four-finger pinch gesture
- Performance has not been measured
- Automated testing is minimal

## Disclaimer
NivorynX is an independent project, not affiliated with or endorsed by Apple. macOS is a trademark of Apple Inc.

> **Status:** early development.
