# iPhone Handler

An original, native SwiftUI iPhone-care app for understanding the device information iOS makes available and finding Apple's own battery and storage settings. It does not attempt to tune, clean, or control iOS.

## Project

- **Xcode project:** `iPhoneHandler/iPhoneHandler.xcodeproj`
- **App source and resources:** `iPhoneHandler/iPhoneHandler/`
- **Unit tests:** `iPhoneHandler/Tests/StorageSnapshotTests.swift`
- **Minimum deployment target:** iOS 16.0, iPhone only
- **Template and license:** No GitHub template was used. The project and artwork were created from scratch; it contains no third-party code or runtime dependencies. Apple SDK frameworks used are SwiftUI, UIKit, Foundation, Combine, and Network.

## Build and run

1. Open `iPhoneHandler/iPhoneHandler.xcodeproj` in Xcode 15 or later.
2. Select the `iPhoneHandler` scheme and an iPhone simulator (iPhone 13 Pro Max is a suitable target) or a connected iPhone.
3. For device installation or distribution, select your Apple Developer Team in **Signing & Capabilities** and choose a unique bundle identifier instead of `com.arenaai.iphonehandler` if needed.
4. Build and run. No special entitlements, configuration profiles, permission prompts, or external services are required.

For App Store submission, archive with your distribution signing team, set the final bundle ID and version, provide the required App Store Connect metadata and privacy disclosures (including a privacy-policy URL), and validate the archive in Xcode. The project includes an app icon and privacy manifest, but has not been through App Store validation.

To run the included unit tests on a Mac with Xcode and an iPhone 13 Pro Max simulator runtime installed:

```sh
xcodebuild test \
  -project iPhoneHandler/iPhoneHandler.xcodeproj \
  -scheme iPhoneHandler \
  -destination 'platform=iOS Simulator,name=iPhone 13 Pro Max'
```

If that simulator runtime is not installed, use Xcode's **Devices and Simulators** window or `xcodebuild -showdestinations` to select an available iPhone simulator.

## What the app reads

- Battery percentage and charging state from `UIDevice` (battery monitoring is enabled only while the app is alive).
- Approximate total and available volume capacity from public Foundation URL resource values. Used space is derived from those values; it may differ from iOS Settings' category totals.
- iOS version from `UIDevice`, network-path/interface status from `NWPathMonitor` (no connectivity request is made), and the system thermal state from `ProcessInfo` (a state, not a temperature in degrees).
- A friendly model name for hardware identifiers this project maps, including iPhone 13 Pro Max (`iPhone14,3`). For unmatched devices it falls back to UIKit's generic model name and the hardware identifier where available. Simulator identity is explicitly marked as a simulator.

The app does not receive battery-health capacity, cycle count, per-app battery use, full storage-category sizes, another app's performance/FPS, or a public control for custom charging limits. Its Settings buttons show the supported navigation path rather than using undocumented Settings URL schemes. The app never deletes user data.

## Privacy and safety

Device readings are kept in memory and are not uploaded or stored as history. The app makes no network requests, has no account, ads, or analytics, and asks for no access to photos, location, contacts, or file contents. Guidance and status notices stay in-app; no push/local notifications or notification permission are used. The only saved preference is the appearance choice in local `UserDefaults`. A privacy manifest documents the app's disk-space display and local UserDefaults use.

Advice is labeled as either **On this device** or **General guidance**. No FPS, charging-speed, battery-life, lag-free, or performance-boost guarantee is made. iOS manages multitasking and device performance; each game controls its own graphics and frame-rate settings.

## Verification status

This repository was prepared in a Linux environment without Xcode, `xcodebuild`, an iOS SDK, or Simulator. The app has **not** been compiled or run here, the included XCTest cases have **not** been executed, and no physical iPhone 13 Pro Max was available for testing. Build, Simulator, device, accessibility, and App Store validation remain to be completed on a Mac with Xcode. Static Swift syntax, asset metadata, property-list, and project-reference checks were completed; these are not a substitute for an Xcode build. The project includes storage-calculation unit tests and explicit unavailable-data states to support further verification.

Before release, verify on an iPhone 13 Pro Max and the iOS 16+ simulator range you intend to support: battery level/state while unplugged and charging; storage values against Settings; the model label; unavailable readings and no-network states; every Settings guide path; absence of permission prompts; VoiceOver and larger Dynamic Type; both appearance modes; and App Store archive/privacy validation.
