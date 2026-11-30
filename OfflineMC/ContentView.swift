import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var network = BedrockNetwork()
    @State private var worldName = "Offline World"
    @State private var hostIP = LocalNetwork.detect().map { $0.address.hasPrefix("172.20.10.") ? "172.20.10.1" : $0.address } ?? "172.20.10.1"
    @State private var portText = "19132"
    @State private var relayEnabled = false

    private var port: UInt16 { UInt16(portText) ?? 19132 }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    VStack(alignment: .leading, spacing: 14) {
                        field("World Name", text: $worldName, icon: "globe.americas.fill")
                        field("Host IP", text: $hostIP, icon: "network")
                        field("Port", text: $portText, icon: "dot.radiowaves.left.and.right", keyboard: .numberPad)
                        HStack(spacing: 8) { Image(systemName: "dot.radiowaves.left.and.right").foregroundStyle(.mint); Text(network.network.map { "Local IP \($0.address)  •  Broadcast \($0.broadcast)" } ?? "Wi-Fi or Personal Hotspot not detected").font(.caption).foregroundStyle(.secondary) }
                    }.padding(18).background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
                    Button { network.isBroadcasting ? network.stop() : network.start(name: worldName, port: port) } label: {
                        Label(network.isBroadcasting ? "Stop Broadcasting" : "Start Broadcasting", systemImage: network.isBroadcasting ? "stop.fill" : "dot.radiowaves.left.and.right")
                            .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 18)
                    }.buttonStyle(.borderedProminent).tint(network.isBroadcasting ? .red : .green).clipShape(RoundedRectangle(cornerRadius: 16))
                    HStack { Label(network.isBroadcasting ? "LIVE" : "IDLE", systemImage: "circle.fill").font(.caption.bold()).foregroundStyle(network.isBroadcasting ? .green : .secondary); Spacer(); Text("\(network.packetsSent) packets sent").font(.subheadline.monospacedDigit()).foregroundStyle(.secondary) }
                    relayCard
                    guide
                    Text(network.status).font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
                }.padding(20)
            }
            .background(Color(red: 0.035, green: 0.055, blue: 0.08).ignoresSafeArea())
            .navigationTitle("OfflineMC").navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }.preferredColorScheme(.dark)
    }
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Image(systemName: "cube.transparent.fill").font(.system(size: 28)); Text("OfflineMC").font(.largeTitle.bold()) }.foregroundStyle(.green)
            Text("Find and share Bedrock worlds on your local network. No internet required.").font(.subheadline).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 6)
    }
    private func field(_ title: String, text: Binding<String>, icon: String, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 7) { Text(title.uppercased()).font(.caption2.bold()).foregroundStyle(.secondary)
            HStack { Image(systemName: icon).foregroundStyle(.green).frame(width: 20); TextField(title, text: text).keyboardType(keyboard).textInputAutocapitalization(.never).autocorrectionDisabled() }
                .padding(12).background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 11))
        }
    }
    private var relayCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: $relayEnabled) { VStack(alignment: .leading, spacing: 3) { Text("UDP relay").font(.headline); Text("Forward traffic to the host world").font(.caption).foregroundStyle(.secondary) } }.tint(.green)
                .onChange(of: relayEnabled) { enabled in if enabled { network.startRelay(host: hostIP, port: port) } else { network.stopRelay() } }
            if relayEnabled { Text("Relay listens on this device at UDP 19133. Configure the joining client to use this device as its relay endpoint.").font(.caption).foregroundStyle(.secondary) }
        }.padding(16).background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
    }
    private var guide: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("HOW TO PLAY").font(.caption.bold()).foregroundStyle(.secondary)
            step(1, "Connect both devices", "Use the same Personal Hotspot or Wi-Fi router.")
            step(2, "Start the host world", "Open the world in Minecraft and enable Multiplayer.")
            step(3, "Broadcast and join", "Tap Start Broadcasting, then look under Friends → LAN Games.")
        }.padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
    }
    private func step(_ number: Int, _ title: String, _ subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) { Text("\(number)").font(.subheadline.bold()).foregroundStyle(.black).frame(width: 28, height: 28).background(.green, in: Circle()); VStack(alignment: .leading, spacing: 3) { Text(title).font(.subheadline.bold()); Text(subtitle).font(.caption).foregroundStyle(.secondary) } }
    }
}
