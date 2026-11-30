# OfflineMC

Native SwiftUI companion for Minecraft Bedrock local play. It detects IPv4 addresses on `en0`, `en2`, or `bridge100`, derives the subnet broadcast address, and sends a RakNet Unconnected Pong (`0x1c`) to UDP port 19132 every 1.5 seconds. The app also includes an optional UDP relay listener (default port 19133) that forwards datagrams to the configured host.

## Build

Install XcodeGen, then run:

```sh
xcodegen generate
xcodebuild -scheme OfflineMC -configuration Release -sdk iphoneos CODE_SIGNING_ALLOWED=NO build
```

The GitHub Actions workflow builds an unsigned app and packages it as `OfflineMC.ipa`.

## Network notes

Both devices must be on the same Wi-Fi network or Personal Hotspot. iOS may require the Local Network permission the first time the app uses UDP. This app is a companion utility: iOS does not provide third-party apps a supported API to add entries directly to Minecraft's Friends/LAN list or to alter Minecraft's destination address. The relay is a raw UDP forwarding endpoint; Minecraft itself must be configured by a compatible client to use it. Discovery and joining behavior depends on the Bedrock client and network access point.
