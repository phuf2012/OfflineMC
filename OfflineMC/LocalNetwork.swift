import Foundation
import Darwin

struct LocalNetwork {
    let address: String
    let broadcast: String

    static func detect() -> LocalNetwork? {
        var head: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&head) == 0, let first = head else { return nil }
        defer { freeifaddrs(head) }
        let preferred = ["en0", "en2", "bridge100"]
        var found: [(String, String, Int)] = []
        var item: UnsafeMutablePointer<ifaddrs>? = first
        while let current = item {
            defer { item = current.pointee.ifa_next }
            let entry = current.pointee
            guard let addr = entry.ifa_addr, Int32(addr.pointee.sa_family) == AF_INET,
                  let mask = entry.ifa_netmask else { continue }
            let name = String(cString: entry.ifa_name)
            guard preferred.contains(name) else { continue }
            let ip = addr.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { String(cString: inet_ntoa($0.pointee.sin_addr)) }
            guard !ip.hasPrefix("127."), !ip.hasPrefix("169.254.") else { continue }
            let ipValue = addr.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { UInt32(bigEndian: $0.pointee.sin_addr.s_addr) }
            let maskValue = mask.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { UInt32(bigEndian: $0.pointee.sin_addr.s_addr) }
            let bcastValue = (ipValue & maskValue) | ~maskValue
            var bcast = in_addr(s_addr: bcastValue.bigEndian)
            let broadcast = String(cString: inet_ntoa(bcast))
            found.append((ip, broadcast, preferred.firstIndex(of: name) ?? 99))
        }
        guard let best = found.sorted(by: { $0.2 < $1.2 }).first else { return nil }
        return LocalNetwork(address: best.0, broadcast: best.1)
    }
}
