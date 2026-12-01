import SwiftUI

struct ProfilesView: View {
    @Binding var selectedProfile: String
    @AppStorage("offlineMC.playerProfiles") private var encodedProfiles = "[\"Player\"]"
    @State private var newProfile = ""
    @FocusState private var nameFieldFocused: Bool

    private var profiles: [String] {
        guard let data = encodedProfiles.data(using: .utf8),
              let values = try? JSONDecoder().decode([String].self, from: data),
              !values.isEmpty else { return ["Player"] }
        return values
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        OfflineMCLogo(size: 64)
                        Text("Player profiles").font(.largeTitle.bold())
                        Text("Save local names for players using this device.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(.top, 12)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("ADD A PLAYER").font(.caption.bold()).tracking(1).foregroundStyle(.secondary)
                        HStack(spacing: 10) {
                            TextField("Player name", text: $newProfile)
                                .textInputAutocapitalization(.words).autocorrectionDisabled()
                                .focused($nameFieldFocused).submitLabel(.done)
                                .onSubmit(addProfile)
                                .padding(13).background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 12))
                            Button(action: addProfile) {
                                Image(systemName: "plus").font(.headline.bold()).foregroundStyle(.black)
                                    .frame(width: 44, height: 44).background(.mint, in: Circle())
                            }.disabled(newProfile.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }.padding(18).offlineCard()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("ON THIS DEVICE").font(.caption.bold()).tracking(1).foregroundStyle(.secondary)
                        ForEach(profiles, id: \.self) { profile in
                            Button { selectedProfile = profile } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: selectedProfile == profile ? "person.crop.circle.fill" : "person.crop.circle")
                                        .font(.title2).foregroundStyle(.mint)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(profile).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                        Text(selectedProfile == profile ? "Selected player" : "Tap to select")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    if selectedProfile == profile { Image(systemName: "checkmark.circle.fill").foregroundStyle(.mint) }
                                }.contentShape(Rectangle()).padding(.vertical, 7)
                            }.buttonStyle(.plain)
                            if profile != profiles.last { Divider().overlay(.white.opacity(0.08)) }
                        }
                        if profiles.count > 1 {
                            Button(role: .destructive, action: removeSelectedProfile) {
                                Label("Remove selected player", systemImage: "trash").font(.caption.weight(.semibold))
                            }.padding(.top, 6)
                        }
                    }.padding(18).offlineCard()

                    Label("Profiles are stored only on this device. They do not sign in to or change a Minecraft account.", systemImage: "lock.shield")
                        .font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 4)
                }.padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(OfflineBackground())
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func addProfile() {
        let name = newProfile.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !profiles.contains(where: { $0.localizedCaseInsensitiveCompare(name) == .orderedSame }) else { return }
        save(profiles + [name])
        selectedProfile = name
        newProfile = ""
        nameFieldFocused = false
    }

    private func removeSelectedProfile() {
        let remaining = profiles.filter { $0 != selectedProfile }
        guard !remaining.isEmpty else { return }
        save(remaining)
        if !remaining.contains(selectedProfile) { selectedProfile = remaining[0] }
    }

    private func save(_ values: [String]) {
        guard let data = try? JSONEncoder().encode(values), let text = String(data: data, encoding: .utf8) else { return }
        encodedProfiles = text
    }
}
