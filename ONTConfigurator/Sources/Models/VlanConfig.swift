import Foundation

// MARK: - VLAN Configuration Model

/// Represents a set of VLAN IDs for a network route.
struct VlanConfig: Equatable, Codable {
    let net: Int
    let tel: Int
    let etv: Int
}

// MARK: - Route Prefix

/// Network location prefix (SL = Silesia, CH = Chorzów).
enum RoutePrefix: String, CaseIterable, Codable {
    case sl = "SL"
    case ch = "CH"

    var displayName: String {
        switch self {
        case .sl: return "SL (Silesia)"
        case .ch: return "CH (Chorzów)"
        }
    }
}

// MARK: - Route

/// A parsed route identifier (e.g., "SL 12.1" → prefix: .sl, major: 12, minor: 1).
struct Route: Hashable, Comparable, CustomStringConvertible {
    let prefix: RoutePrefix
    let major: Int
    let minor: Int

    var key: String {
        "\(prefix.rawValue) \(major).\(minor)"
    }

    var description: String { key }

    /// Numeric-only identifier (e.g., "12.1").
    var numericId: String {
        "\(major).\(minor)"
    }

    /// Underscore-separated numeric identifier (e.g., "12_1").
    var underscoreId: String {
        "\(major)_\(minor)"
    }

    static func < (lhs: Route, rhs: Route) -> Bool {
        if lhs.prefix.rawValue != rhs.prefix.rawValue {
            return lhs.prefix.rawValue < rhs.prefix.rawValue
        }
        if lhs.major != rhs.major {
            return lhs.major < rhs.major
        }
        return lhs.minor < rhs.minor
    }
}

// MARK: - VLAN Database

/// Central database mapping routes to their VLAN configurations.
struct VlanDatabase {
    static let shared = VlanDatabase()

    let entries: [Route: VlanConfig]

    var sortedRoutes: [Route] {
        entries.keys.sorted()
    }

    private init() {
        var map: [Route: VlanConfig] = [:]

        let rawData: [(String, Int, Int, Int)] = [
            // CH routes
            ("CH 0.0", 419, 420, 1372),
            ("CH 0.1", 422, 423, 1373),
            ("CH 1.0", 425, 426, 1374),
            ("CH 1.1", 428, 429, 1375),
            ("CH 2.0", 431, 432, 1376),
            ("CH 2.1", 434, 435, 1377),
            // SL routes
            ("SL 0.0", 401, 402, 1366),
            ("SL 0.1", 404, 405, 1367),
            ("SL 1.0", 407, 408, 1368),
            ("SL 1.1", 410, 411, 1369),
            ("SL 2.0", 413, 414, 1370),
            ("SL 2.1", 416, 417, 1371),
            ("SL 4.0", 461, 462, 1351),
            ("SL 4.1", 464, 465, 1351),
            ("SL 5.0", 437, 438, 1353),
            ("SL 5.1", 440, 441, 1353),
            ("SL 6.0", 467, 468, 1355),
            ("SL 6.1", 470, 471, 1355),
            ("SL 7.0", 443, 444, 1357),
            ("SL 7.1", 446, 447, 1357),
            ("SL 10.0", 472, 473, 1359),
            ("SL 10.1", 472, 473, 1359),
            ("SL 11.0", 449, 450, 1360),
            ("SL 11.1", 452, 453, 1360),
            ("SL 12.0", 472, 473, 1362),
            ("SL 12.1", 472, 473, 1363),
            ("SL 13.0", 455, 456, 1364),
            ("SL 13.1", 651, 459, 1365),
        ]

        for (key, net, tel, etv) in rawData {
            if let route = VlanDatabase.parseRouteKey(key) {
                map[route] = VlanConfig(net: net, tel: tel, etv: etv)
            }
        }

        self.entries = map
    }

    /// Parse a route string like "SL 12.1" into a Route struct.
    static func parseRouteKey(_ key: String) -> Route? {
        let parts = key.split(separator: " ")
        guard parts.count == 2,
              let prefix = RoutePrefix(rawValue: String(parts[0])) else {
            return nil
        }

        let numbers = parts[1].split(separator: ".")
        guard numbers.count == 2,
              let major = Int(numbers[0]),
              let minor = Int(numbers[1]) else {
            return nil
        }

        return Route(prefix: prefix, major: major, minor: minor)
    }

    /// Look up VLAN config for a given route.
    func config(for route: Route) -> VlanConfig? {
        entries[route]
    }
}
