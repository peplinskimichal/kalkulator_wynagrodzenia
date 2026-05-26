import Foundation

// MARK: - Configuration Mode

/// Defines whether the ONT configuration uses tagged or untagged VLANs.
enum ConfigMode: Int, CaseIterable {
    case tagged = 0
    case untagged = 1

    var displayName: String {
        switch self {
        case .tagged: return "Tagged"
        case .untagged: return "Untagged"
        }
    }

    var statusMessage: String {
        switch self {
        case .tagged: return "Wygenerowano tryb Tagged."
        case .untagged: return "Wygenerowano tryb Untagged."
        }
    }
}
