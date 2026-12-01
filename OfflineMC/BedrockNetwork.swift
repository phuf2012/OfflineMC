import Foundation
import Combine
import Network

@MainActor
final class BedrockNetwork: ObservableObject {
    @Published private(set) var isBroadcasting = false
    @Published private(set) var packetsSent = 0
    @Published private(set) var status = "Ready"
    @Published private(set) var network = LocalNetwork.detect()
    private var timer: DispatchSourceTimer?
    private var sender: NWConnection?
    private var listener: NWListener?
    private var relayConnections: [ObjectIdentifier: NWConnection] = [:]

    func refresh() { network = LocalNetwork.detect() }

    func start(name: String, port: UInt16) {
        guard !isBroadcasting else { return }
        refresh()
        guard let network else { status = "No supported local interface found"; return }
        guard let endpointPort = NWEndpoint.Port(rawValue: port) else { status = "Invalid port"; return }
        let params = NWParameters.udp
        params.allowLocalEndpointReuse = true
        let conn = NWConnection(host: NWEndpoint.Host(network.broadcast), port: endpointPort, using: params)
        sender = conn
        conn.stateUpdateHandler = { [weak self] state in
            Task { @MainActor in
                switch state {
                case .failed(let error):
                    self?.failBroadcast(error)
                case .waiting(let error):
                    self?.status = Self.broadcastErrorMessage(error)
                case .ready:
                    self?.status = "Broadcasting on \(network.broadcast):\(port)"
                default:
                    break
                }
            }
        }
        conn.start(queue: .global(qos: .utility))
        let source = DispatchSource.makeTimerSource(queue: .global(qos: .utility))
        source.schedule(deadline: .now(), repeating: .milliseconds(1500))
        source.setEventHandler { [weak self, weak conn] in
            guard let conn else { return }
            let payload = Self.pong(worldName: name, port: port)
            conn.send(content: payload, completion: .contentProcessed { error in
                Task { @MainActor in
                    if error == nil { self?.packetsSent += 1 }
                    else if let error { self?.failBroadcast(error) }
                }
            })
        }
        timer = source
        source.resume()
        isBroadcasting = true
    }

    func stop() {
        timer?.cancel(); timer = nil
        sender?.cancel(); sender = nil
        isBroadcasting = false
        status = "Broadcast stopped"
    }

    private func failBroadcast(_ error: NWError) {
        timer?.cancel(); timer = nil
        sender?.cancel(); sender = nil
        isBroadcasting = false
        status = Self.broadcastErrorMessage(error)
    }

    private static func broadcastErrorMessage(_ error: NWError) -> String {
        if case let .posix(code) = error, code == .EACCES || code == .EPERM {
            return "iOS denied UDP broadcast. Allow Local Network access and install a build signed with Apple's approved Multicast Networking entitlement."
        }
        return "Broadcast failed: \(error.localizedDescription)"
    }

    // Bedrock RakNet Unconnected Pong: ID, timestamp, server GUID, magic, then MOTD.
    private static func pong(worldName: String, port: UInt16) -> Data {
        let serverID = UInt64.random(in: 1...UInt64.max)
        var packet = Data([0x1c])
        append(UInt64(Date().timeIntervalSince1970 * 1000), to: &packet)
        append(serverID, to: &packet)
        packet.append(contentsOf: [0x00,0xff,0xff,0x00,0xfe,0xfe,0xfe,0xfe,0xfd,0xfd,0xfd,0xfd,0x12,0x34,0x56,0x78])
        let motd = "MCPE;\(worldName);671;1.20.81;0;10;\(serverID);OfflineMC;Survival;1;\(port);\(port);"
        let bytes = Data(motd.utf8)
        append(UInt16(bytes.count), to: &packet)
        packet.append(bytes)
        return packet
    }
    private static func append<T: FixedWidthInteger>(_ value: T, to data: inout Data) {
        var big = value.bigEndian
        withUnsafeBytes(of: &big) { data.append(contentsOf: $0) }
    }

    func startRelay(host: String, port: UInt16, listenPort: UInt16 = 19133) {
        stopRelay()
        guard let listen = NWEndpoint.Port(rawValue: listenPort), let remotePort = NWEndpoint.Port(rawValue: port) else { status = "Invalid relay port"; return }
        do {
            let relay = try NWListener(using: .udp, on: listen)
            relay.newConnectionHandler = { [weak self] incoming in
                incoming.start(queue: .global(qos: .utility))
                self?.receiveRelay(incoming, host: host, port: remotePort)
            }
            relay.stateUpdateHandler = { [weak self] state in
                if case .ready = state { Task { @MainActor in self?.status = "UDP relay listening on \(listenPort) → \(host):\(port)" } }
            }
            listener = relay
            relay.start(queue: .global(qos: .utility))
        } catch { status = "Relay error: \(error.localizedDescription)" }
    }
    nonisolated private func receiveRelay(_ incoming: NWConnection, host: String, port: NWEndpoint.Port) {
        incoming.receiveMessage { [weak self] data, _, _, error in
            guard let self, let data, error == nil else { return }
            let outgoing = NWConnection(host: NWEndpoint.Host(host), port: port, using: .udp)
            outgoing.start(queue: .global(qos: .utility))
            outgoing.send(content: data, completion: .contentProcessed { _ in
                outgoing.receiveMessage { response, _, _, _ in
                    if let response { incoming.send(content: response, completion: .contentProcessed { _ in }) }
                    outgoing.cancel()
                    self.receiveRelay(incoming, host: host, port: port)
                }
            })
        }
    }
    func stopRelay() { listener?.cancel(); listener = nil; relayConnections.values.forEach { $0.cancel() }; relayConnections.removeAll() }
}
