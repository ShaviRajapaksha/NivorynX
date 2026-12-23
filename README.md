<h1 align="center">
  <br>
  <a href="https://github.com/ShaviRajapaksha/NivorynX"><img src="assets/NivorynX.png" alt="NivorynX app icon" width="150"></a>
  <br>
  NivorynX
  <br>
</h1>

<p align="center">
  <strong>Your Apps, Your Space.</strong><br>
  A customizable app drawer for macOS, built with Swift, SwiftUI and AppKit.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14%2B-yellow?logo=apple&logoColor=white" alt="macOS 14 or later" />
  <img src="https://img.shields.io/badge/Swift-6%2B-F05138?logo=swift&logoColor=white" alt="Swift 6 or later" />
  <img src="https://img.shields.io/badge/SwiftUI%20%2B%20AppKit-native-0A84FF" alt="Native SwiftUI and AppKit" />
  <img src="https://img.shields.io/badge/network-none-30D158" alt="No network connections" />
</p>

NivorynX lets you search, organize and launch your apps from one clean, translucent window. Group apps into folders, hide the ones you don't want to see without uninstalling them, and open the drawer with a keyboard shortcut or hot corner.

<p align="center">
<img width="1280" height="800" alt="IMAGE 2026-12-24 00_08_37" src="https://github.com/user-attachments/assets/66380b59-102d-47c1-a7f1-a202db752b19" />
</p>

> **Status:** early development, so expect bugs.

## Features
- Translucent drawer with search, categories, suggested apps and a vertically scrolling grid
- Folders, drag to rearrange, and sorting by name, custom order or date added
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
git clone https://github.com/ShaviRajapaksha/NivorynX.git
cd NivorynX
./Scripts/build.sh
cp -R dist/NivorynX.app /Applications/
open /Applications/NivorynX.app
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
