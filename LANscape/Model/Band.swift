import Foundation

nonisolated enum Band: String, Sendable, Hashable, CaseIterable, Comparable {
    case ghz24 = "ng"
    case ghz5 = "na"
    case ghz6 = "6e"

    var label: String {
        switch self {
        case .ghz24: "2.4 GHz"
        case .ghz5: "5 GHz"
        case .ghz6: "6 GHz"
        }
    }

    private var order: Int {
        switch self {
        case .ghz24: 0
        case .ghz5: 1
        case .ghz6: 2
        }
    }

    static func < (lhs: Band, rhs: Band) -> Bool { lhs.order < rhs.order }

    /// `wlanconf` uses "2g/5g/6g"; device radio tables use "ng/na/6e".
    /// "2.4 / 5 / 6 GHz".
    static func listLabel(_ bands: [Band]) -> String {
        let numbers = bands.sorted().map { band in
            switch band {
            case .ghz24: "2.4"
            case .ghz5: "5"
            case .ghz6: "6"
            }
        }
        return String(localized: "\(numbers.joined(separator: " / ")) GHz")
    }

    init?(wlanBand: String) {
        switch wlanBand {
        case "2g": self = .ghz24
        case "5g": self = .ghz5
        case "6g": self = .ghz6
        default: return nil
        }
    }
}
