# OfflineMC

OfflineMC is a native SwiftUI companion app for Minecraft Bedrock local multiplayer. Version 1.0.2 Beta adds a custom cube-and-signal app icon, an iOS 26 Liquid Glass treatment with an iOS 16-compatible fallback, and dedicated Host, Settings, and local Player Profiles tabs. It detects a supported local IPv4 interface, shows the subnet broadcast address, and sends RakNet Unconnected Pong discovery datagrams on UDP port `19132` every 1.5 seconds. An optional UDP relay can forward datagrams to a configured host.

## Download OfflineMC 1.0.2 Beta

Get the latest release here: **[OfflineMC 1.0.2 Beta](https://github.com/phuf2012/OfflineMC/releases/tag/v1.0.2-beta)**. Download `OfflineMC.ipa` from the release assets.

The published 1.0.2 Beta IPA is an **unsigned development build**. iOS will not install it directly from the Files app. Sign it with an Apple development certificate or use a compatible sideloading tool before installing it. This IPA is not signed for App Store distribution.

## Features

- Dark SwiftUI interface with editable world name, host IP, and UDP port.
- Host, Settings, and local Player Profiles tabs.
- Custom cube-and-signal app icon; Liquid Glass cards on iOS 26+ with a material fallback on earlier supported iOS versions.
- Local IPv4 detection using `getifaddrs`, checking `en0`, `en2`, and `bridge100`.
- Subnet broadcast calculation from the detected address and netmask.
- RakNet Unconnected Pong (`0x1c`) packet broadcaster with a live send counter.
- Optional UDP relay listener on port `19133`, forwarding to the configured host and port.
- Three-step local play guide.
- iOS 16+ deployment target.

## Play over a local network

1. Connect the devices to the same Wi-Fi router or Personal Hotspot.
2. Open the Minecraft Bedrock world on the host device and enable multiplayer for that world.
3. Open OfflineMC, allow Local Network access when prompted, and start broadcasting. Check **Friends → LAN Games** on the joining device.

The app checks `en0`, `en2`, and `bridge100` for a local IPv4 address and derives the subnet broadcast address from its netmask. The Host IP field defaults to `172.20.10.1` when the detected address is in the common iPhone hotspot range (`172.20.10.x`); otherwise it uses the detected address. Both Host IP and port are editable.

## iOS UDP broadcast permission

iOS requires the Apple-approved com.apple.developer.networking.multicast entitlement to send UDP broadcast. OfflineMC declares this entitlement in OfflineMC.entitlements, but Apple must approve it for the developer account and the app must be code-signed with a provisioning profile that includes it. The unsigned GitHub Actions IPA cannot enable broadcast by itself. Request access from [Apple's Multicast Networking Entitlement page](https://developer.apple.com/contact/request/networking-multicast). Also allow OfflineMC under **Settings → Privacy & Security → Local Network** on the iPhone.

## Player profiles

The Players tab stores player display names locally on this device and lets you choose the active profile shown on the Host screen. It does not sign in to Minecraft or connect to Microsoft.

## UDP relay

The optional relay listens on UDP `19133` on the device running OfflineMC and forwards datagrams to the configured Host IP and port. Minecraft must have a compatible way to direct its UDP traffic through that relay endpoint.

## Limitations

- iOS does not expose a supported API for third-party apps to add a world directly to Minecraft's LAN list or change Minecraft's join destination. OfflineMC cannot inject an entry into Minecraft's UI.
- The relay forwards raw UDP datagrams. Minecraft must support a compatible way to target the relay device and port.
- The broadcaster advertises a sample Bedrock protocol/version string. Minecraft versions may require a matching protocol string, so discovery display and joining compatibility can vary by game version.
- iOS may suspend networking when the app is backgrounded. Keep OfflineMC in the foreground while broadcasting or relaying.
- The router or hotspot must allow local device-to-device traffic and UDP broadcast. Guest or client isolation can prevent discovery even without internet access.

## Build from source (optional)

Most users can download the IPA from the release above; you do not need to build it yourself. To compile the project, use macOS with Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
brew install xcodegen
xcodegen generate
xcodebuild -scheme OfflineMC -configuration Release -sdk iphoneos CODE_SIGNING_ALLOWED=NO build
```

The GitHub Actions workflow at `.github/workflows/build-ipa.yml` also builds an unsigned IPA on pushes to `main` or `master` and can be run manually from the Actions tab. Each run uploads an `OfflineMC-ipa` artifact.

## Project layout

```text
OfflineMC/
  BedrockNetwork.swift   # UDP broadcaster and optional relay
  ContentView.swift      # Host tab and broadcast controls
  SettingsView.swift     # Network preferences
  ProfilesView.swift     # Local player profiles
  BrandStyle.swift       # Logo and Liquid Glass styling
  Assets.xcassets/       # App icon
  LocalNetwork.swift     # getifaddrs interface and subnet detection
  OfflineMCApp.swift     # App entry point
.github/workflows/
  build-ipa.yml          # Unsigned iOS IPA build
project.yml              # XcodeGen project definition
```
