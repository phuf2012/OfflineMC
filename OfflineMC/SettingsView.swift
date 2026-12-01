import SwiftUI
import UIKit

struct SettingsView: View {
    @ObservedObject var network: BedrockNetwork
    @Binding var hostIP: String
    @Binding var portText: String
    @Binding var worldName: String
    @AppStorage("offlineMC.keepScreenAwake") private var keepScreenAwake = true
    @AppStorage("offlineMC.haptics") private var hapticsEnabled = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Settings").font(.largeTitle.bold())
                            Text("Make your local setup yours.").font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        OfflineMCLogo(size: 52)
                    }.padding(.top, 12)

                    VStack(alignment: .leading, spacing: 14) {
                        Text("HOST DEFAULTS").font(.caption.bold()).tracking(1).foregroundStyle(.secondary)
                        OfflineField(title: "World name", text: $worldName, icon: "globe")
                        OfflineField(title: "Host IP", text: $hostIP, icon: "network")
                        OfflineField(title: "Port", text: $portText, icon: "number", keyboard: .numberPad)
                        Text("These values are shared with the Host tab and saved on this device.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.padding(18).offlineCard()

                    VStack(spacing: 0) {
                        Toggle("Keep screen awake while playing", isOn: $keepScreenAwake)
                            .tint(.mint).padding(.vertical, 14)
                            .onChange(of: keepScreenAwake) { UIApplication.shared.isIdleTimerDisabled = $0 }
                        Divider().overlay(.white.opacity(0.08))
                        Toggle("Haptic feedback", isOn: $hapticsEnabled)
                            .tint(.mint).padding(.vertical, 14)
                    }.padding(.horizontal, 18).offlineCard()
                        .onAppear { UIApplication.shared.isIdleTimerDisabled = keepScreenAwake }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("LOCAL NETWORK").font(.caption.bold()).tracking(1).foregroundStyle(.secondary)
                            Spacer()
                            Button { network.refresh() } label: { Label("Refresh", systemImage: "arrow.clockwise").font(.caption.bold()) }
                                .buttonStyle(.borderless).tint(.mint)
                        }
                        settingRow("Interface address", network.network?.address ?? "Not detected", icon: "wifi")
                        settingRow("Subnet broadcast", network.network?.broadcast ?? "Unavailable", icon: "dot.radiowaves.left.and.right")
                        Text("Allow OfflineMC under iOS Settings → Privacy & Security → Local Network.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.padding(18).offlineCard()

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("OfflineMC").font(.subheadline.weight(.semibold))
                            Text("Version 1.0.2 Beta").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("iOS 16+").font(.caption.bold()).foregroundStyle(.mint)
                    }.padding(18).offlineCard()
                }.padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(OfflineBackground())
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func settingRow(_ title: String, _ value: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(.mint).frame(width: 20)
            Text(title).font(.subheadline)
            Spacer()
            Text(value).font(.caption.monospaced()).foregroundStyle(.secondary).lineLimit(1)
        }
    }
}
