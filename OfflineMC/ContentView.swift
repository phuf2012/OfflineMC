import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var network = BedrockNetwork()
    @AppStorage("offlineMC.worldName") private var worldName = "Offline World"
    @AppStorage("offlineMC.hostIP") private var hostIP = LocalNetwork.detect().map { $0.address.hasPrefix("172.20.10.") ? "172.20.10.1" : $0.address } ?? "172.20.10.1"
    @AppStorage("offlineMC.port") private var portText = "19132"
    @AppStorage("offlineMC.selectedProfile") private var selectedProfile = "Player"
    @State private var relayEnabled = false

    var body: some View {
        TabView {
            HostView(network: network, worldName: $worldName, hostIP: $hostIP, portText: $portText, relayEnabled: $relayEnabled, selectedProfile: selectedProfile)
                .tabItem { Label("Host", systemImage: "dot.radiowaves.left.and.right") }
            SettingsView(network: network, hostIP: $hostIP, portText: $portText, worldName: $worldName)
                .tabItem { Label("Settings", systemImage: "gearshape") }
            ProfilesView(selectedProfile: $selectedProfile)
                .tabItem { Label("Players", systemImage: "person.crop.circle") }
        }
        .tint(.mint)
        .preferredColorScheme(.dark)
        .task { network.refresh() }
    }
}

private struct HostView: View {
    @ObservedObject var network: BedrockNetwork
    @Binding var worldName: String
    @Binding var hostIP: String
    @Binding var portText: String
    @Binding var relayEnabled: Bool
    @AppStorage("offlineMC.haptics") private var hapticsEnabled = true
    let selectedProfile: String
    private var port: UInt16 { UInt16(portText) ?? 19132 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    HStack(spacing: 14) {
                        OfflineMCLogo(size: 62)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("OfflineMC").font(.largeTitle.bold())
                            Text("LOCAL WORLDS. NO INTERNET.").font(.caption2.bold().tracking(1.2)).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(.top, 8)

                    VStack(alignment: .leading, spacing: 14) {
                        Text("HOST WORLD").font(.caption.bold()).tracking(1.1).foregroundStyle(.secondary)
                        OfflineField(title: "World name", text: $worldName, icon: "globe.americas.fill")
                        HStack(spacing: 12) {
                            OfflineField(title: "Host IP", text: $hostIP, icon: "network")
                            OfflineField(title: "Port", text: $portText, icon: "number", keyboard: .numberPad).frame(maxWidth: 105)
                        }
                        HStack(spacing: 8) {
                            Image(systemName: "wifi").foregroundStyle(.mint)
                            Text(network.network.map { "\($0.address)  ·  Broadcast \($0.broadcast)" } ?? "Connect to Wi-Fi or Personal Hotspot")
                                .font(.caption).foregroundStyle(.secondary).lineLimit(2)
                        }
                    }.padding(18).offlineCard()

                    Button(action: toggleBroadcast) {
                        HStack(spacing: 10) {
                            Image(systemName: network.isBroadcasting ? "stop.fill" : "dot.radiowaves.left.and.right")
                            Text(network.isBroadcasting ? "Stop Broadcasting" : "Start Broadcasting")
                        }.font(.headline).frame(maxWidth: .infinity).padding(.vertical, 17)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(network.isBroadcasting ? .red : .mint)
                    .clipShape(Capsule())

                    HStack(spacing: 12) {
                        Image(systemName: network.isBroadcasting ? "dot.radiowaves.left.and.right" : "moon.zzz.fill")
                            .font(.title3).foregroundStyle(network.isBroadcasting ? .mint : .secondary)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(network.isBroadcasting ? "Broadcasting" : "Ready to host").font(.subheadline.weight(.semibold))
                            Text(network.status).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(network.packetsSent)").font(.title3.monospacedDigit().bold())
                            Text("PACKETS").font(.caption2.bold()).foregroundStyle(.secondary)
                        }
                    }.padding(16).offlineCard()

                    HStack {
                        Label(selectedProfile, systemImage: "person.fill")
                        Spacer()
                        Text("LOCAL PLAYER").font(.caption2.bold()).tracking(0.8).foregroundStyle(.secondary)
                    }.font(.caption).foregroundStyle(.mint).padding(.horizontal, 4)

                    relaySection
                    guide
                }.padding(.horizontal, 18).padding(.bottom, 20)
            }
            .background(OfflineBackground())
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func toggleBroadcast() {
        if hapticsEnabled { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
        if network.isBroadcasting { network.stop() } else { network.start(name: worldName, port: port) }
    }

    private var relaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $relayEnabled) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("UDP relay").font(.subheadline.weight(.semibold))
                    Text("Forward traffic to the host address").font(.caption).foregroundStyle(.secondary)
                }
            }.tint(.mint)
                .onChange(of: relayEnabled) { enabled in
                    if enabled { network.startRelay(host: hostIP, port: port) } else { network.stopRelay() }
                }
            if relayEnabled {
                Text("Listening on this device at UDP 19133. The joining client needs a compatible way to use this relay.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }.padding(16).offlineCard()
    }

    private var guide: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("QUICK START").font(.caption.bold()).tracking(1).foregroundStyle(.secondary)
            GuideRow(number: 1, title: "Connect both devices", subtitle: "Use the same hotspot or Wi-Fi router.")
            GuideRow(number: 2, title: "Open your Minecraft world", subtitle: "Enable Multiplayer in the world's settings.")
            GuideRow(number: 3, title: "Broadcast and join", subtitle: "Check Friends → LAN Games on the other device.")
        }.padding(18).offlineCard()
    }
}

private struct GuideRow: View {
    let number: Int
    let title: String
    let subtitle: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)").font(.caption.bold()).foregroundStyle(.black)
                .frame(width: 26, height: 26).background(.mint, in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

struct OfflineField: View {
    let title: String
    @Binding var text: String
    let icon: String
    var keyboard: UIKeyboardType = .default
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title.uppercased()).font(.caption2.bold()).tracking(0.7).foregroundStyle(.secondary)
            HStack(spacing: 9) {
                Image(systemName: icon).foregroundStyle(.mint).frame(width: 18)
                TextField(title, text: $text).keyboardType(keyboard).textInputAutocapitalization(.never).autocorrectionDisabled()
            }.padding(12).background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}
