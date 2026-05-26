import Foundation

// MARK: - MAC Address Validator

/// Validates and normalizes MAC address strings.
struct MacAddressValidator {

    /// Supported MAC address formats:
    /// - Colon-separated: "EC:CD:6D:82:4F:CC"
    /// - Hyphen-separated: "EC-CD-6D-82-4F-CC"
    /// - No separator: "ECCD6D824FCC"
    /// - Dot-separated (Cisco): "ECCD.6D82.4FCC"
    private static let patterns: [String] = [
        #"^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$"#,         // AA:BB:CC:DD:EE:FF
        #"^([0-9A-Fa-f]{2}-){5}[0-9A-Fa-f]{2}$"#,         // AA-BB-CC-DD-EE-FF
        #"^[0-9A-Fa-f]{12}$"#,                              // AABBCCDDEEFF
        #"^([0-9A-Fa-f]{4}\.){2}[0-9A-Fa-f]{4}$"#,        // AABB.CCDD.EEFF
    ]

    /// Validates that the given string is a well-formed MAC address.
    static func isValid(_ mac: String) -> Bool {
        let trimmed = mac.trimmingCharacters(in: .whitespacesAndNewlines)
        return patterns.contains { pattern in
            trimmed.range(of: pattern, options: .regularExpression) != nil
        }
    }

    /// Normalizes a MAC address to colon-separated uppercase format (AA:BB:CC:DD:EE:FF).
    static func normalize(_ mac: String) -> String? {
        let trimmed = mac.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isValid(trimmed) else { return nil }

        // Strip all separators to get raw hex
        let hex = trimmed
            .replacingOccurrences(of: ":", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: ".", with: "")
            .uppercased()

        guard hex.count == 12 else { return nil }

        // Re-format as colon-separated pairs
        var result: [String] = []
        var index = hex.startIndex
        for _ in 0..<6 {
            let next = hex.index(index, offsetBy: 2)
            result.append(String(hex[index..<next]))
            index = next
        }

        return result.joined(separator: ":")
    }
}
