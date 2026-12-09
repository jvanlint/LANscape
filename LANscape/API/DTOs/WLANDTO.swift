import Foundation

nonisolated struct WLANDTO: Decodable, Sendable, Equatable {
    let id: String
    let name: String
    let enabled: Bool?
    let wlanBands: [String]?
    let wlanBand: String?
    let wpaMode: String?
    let wpa3Support: Bool?
    let hideSSID: Bool?
    let networkconfID: String?

    enum CodingKeys: String, CodingKey {
        case name, enabled
        case id = "_id"
        case wlanBands = "wlan_bands"
        case wlanBand = "wlan_band"
        case wpaMode = "wpa_mode"
        case wpa3Support = "wpa3_support"
        case hideSSID = "hide_ssid"
        case networkconfID = "networkconf_id"
    }
}
