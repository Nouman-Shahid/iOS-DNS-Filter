# iOS DNS Filter

A Flutter iOS application that blocks ads and trackers using two independent methods — system-wide DNS filtering and Safari Content Blocking — giving users full-device and in-browser protection.

## Repository Structure

| Directory | Role |
|---|---|
| `lib/modules/home/` | Home screen, DNS settings widget, content blocker controls |
| `lib/modules/onboarding/` | Three-step onboarding flow |
| `lib/modules/settings/` | Settings screen, paywall, and pro unlock |
| `lib/services/` | DNS service and Safari content blocker service |
| `lib/data/` | Preference repository for persistent state |
| `lib/theme/` | App colors, text theme, and light/dark theme config |
| `lib/utils/` | Shared UI widgets |
| `ios/Runner/` | Flutter app target with native Swift plugins |
| `ios/AdBlockerExtension/` | Safari Content Blocker native extension |
| `assets/` | Icons, images, fonts, and Lottie animations |

## How It Works

### DNS Filtering (System-wide)
Configures iOS DNS settings via `NEDNSSettingsManager` to route all device traffic through a filtering DNS server. Blocks ad and tracker domains across every app on the device — not just the browser.

### Safari Content Blocking (In-browser)
Uses a native iOS App Extension (`AdBlockerExtension`) that supplies a `blockerList.json` rule set to Safari. Safari enforces the rules natively at the engine level — zero performance overhead.

Both modes can be enabled independently or together.

## Features

- **System-wide DNS blocking** — blocks ads across all apps via `NEDNSSettingsManager`
- **VPN-based DNS** — alternative DNS routing via `NETunnelProviderManager` for broader compatibility
- **Safari Content Blocker** — native extension with JSON rule list served to Safari
- **Three-step Onboarding** — guided setup with visual mockups and enable instructions
- **Paywall / Pro Tier** — unlock premium features via in-app purchase
- **Persistent State** — DNS and blocker toggles saved to `shared_preferences`
- **Dark UI** — SF Pro typography with a system-native iOS aesthetic

## Tech Stack

- Flutter 3 (Dart) — cross-platform UI targeting iOS
- `flutter_riverpod` — reactive state management
- `lottie` — Lottie animations for onboarding
- `flutter_svg` — SVG icon rendering
- `shared_preferences` — local state persistence
- `sizer` — responsive layout sizing
- Swift — native iOS plugins (`DNSManagerPlugin`, `AppDelegate`)
- `NetworkExtension` framework — DNS and VPN configuration
- `SafariServices` framework — content blocker extension

## Getting Started

```bash
flutter pub get
flutter run
```

> iOS only. Requires a physical device for DNS and Safari extension features — both use entitlements not available in Simulator.

## Native Plugins

| Plugin | Framework | Purpose |
|---|---|---|
| `DNSManagerPlugin.swift` | `NetworkExtension` | Install, remove, and query DNS + VPN configs |
| `AppDelegate.swift` | `SafariServices` | Enable, disable, and reload the content blocker extension |
