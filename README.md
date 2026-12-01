# OfflineMC

OfflineMC is a native SwiftUI companion app for Minecraft Bedrock local multiplayer. It detects a supported local IPv4 interface, shows the subnet broadcast address, and sends RakNet Unconnected Pong discovery datagrams on UDP port `19132` every 1.5 seconds. An optional UDP relay can forward datagrams to a configured host.

## Features

- Dark SwiftUI interface with editable world name, host IP, and UDP port.
- Local IPv4 detection using `getifaddrs`, checking `en0`, `en2`, and `bridge100`.
- Subnet broadcast calculation from the detected address and netmask.
- RakNet Unconnected Pong (`0x1c`) packet broadcaster with a live send counter.
- Optional UDP relay listener on port `19133`, forwarding to the configured host and port.
- Three-step local play guide.
- XcodeGen project targeting iOS 16 and a GitHub Actions workflow that builds an unsigned IPA.

## Build with Xcode

Requirements: macOS, Xcode with the iOS SDK, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
brew install xcodegen
xcodegen generate
xcodebuild -scheme OfflineMC -configuration Release -sdk iphoneos CODE_SIGNING_ALLOWED=NO build
```

The generated app is written under `build/Build/Products/Release-iphoneos/OfflineMC.app` when using the workflow's derived data path. The unsigned IPA is intended for development workflows and is not ready for App Store distribution.

## Build an IPA with GitHub Actions

The workflow at `.github/workflows/build-ipa.yml` runs on pushes to `main` or `master` and can also be started manually from the Actions tab. It installs XcodeGen, generates the Xcode project, builds without code signing, packages `Payload/OfflineMC.app` as `OfflineMC.ipa`, and uploads the IPA as the `OfflineMC-ipa` artifact.

## Use on a local network

1. Connect the devices to the same Wi-Fi router or Personal Hotspot.
2. Open the Minecraft Bedrock world on the host device and enable multiplayer for that world.
3. Open OfflineMC and allow Local Network access when iOS asks. Start broadcasting, then check **Friends → LAN Games** on the joining device.

The app detects local addresses on `en0`, `en2`, and `bridge100`. The Host IP field initially uses `172.20.10.1` for a detected `172.20.10.x` Personal Hotspot address, or the detected address otherwise. Both Host IP and port are editable.

## UDP relay

The optional relay listens on UDP `19133` on the device running OfflineMC and forwards datagrams to the Host IP and port entered in the app. Enable the relay on the joining device when using a compatible client that can direct its UDP traffic through that endpoint.

## Limitations

- iOS does not expose a supported API for third-party apps to add a world directly to Minecraft's LAN list or change Minecraft's join destination. OfflineMC cannot inject an entry into Minecraft's UI.
- The relay forwards raw UDP datagrams; Minecraft must support a compatible way to target the relay device and port.
- The app advertises a sample Bedrock protocol/version string in the Pong. Minecraft client versions may require a matching protocol string, so discovery display and joining compatibility can vary by game version.
- iOS may suspend network activity when the app is backgrounded. Keep OfflineMC in the foreground while broadcasting or relaying.
- The router or hotspot must allow local device-to-device traffic and UDP broadcast. Guest isolation or client isolation can prevent discovery even without internet access.

## Project layout

```text
OfflineMC/
  BedrockNetwork.swift   # UDP broadcaster and optional relay
  ContentView.swift      # SwiftUI interface
  LocalNetwork.swift     # getifaddrs interface and subnet detection
  OfflineMCApp.swift     # App entry point
.github/workflows/
  build-ipa.yml          # Unsigned iOS IPA build
project.yml              # XcodeGen project definition
```
