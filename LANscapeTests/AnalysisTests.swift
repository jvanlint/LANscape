import Foundation
import Testing
@testable import LANscape

@Suite("Health, clients and patterns")
struct AnalysisTests {
    @Test func healthPriorities() {
        let offlineAP = Fixtures.accessPoint("Office", online: false, radios: [])
        #expect(Analysis.health(live: Fixtures.live(internetUp: false), thresholds: Thresholds()) == .internetDown)
        #expect(Analysis.health(live: Fixtures.live(devices: [offlineAP]), thresholds: Thresholds()).summary == "Office offline")
        #expect(Analysis.health(live: Fixtures.live(latency: 45), thresholds: Thresholds()).level == .warning)
        #expect(Analysis.health(live: Fixtures.live(), thresholds: Thresholds()).level == .ok)
    }

    @Test func wifiExperienceIgnoresWiredAndUnknown() {
        let clients = [
            Fixtures.client("a", satisfaction: 100),
            Fixtures.client("b", satisfaction: 70),
            Fixtures.client("c", satisfaction: nil),
            Fixtures.client("wired", wired: true, satisfaction: 0),
        ]
        #expect(Analysis.wifiExperience(clients) == 85)
    }

    @Test("Attention lists each client once, most serious reason first")
    func attentionOrdering() {
        let slow = Fixtures.client("slow", signal: -80, satisfaction: 60)
        let weak = Fixtures.client("weak", signal: -80)
        let roamer = Fixtures.client("roamer")
        let hotspot = RoamingHotspot(client: roamer, perDay: 40, stats: RoamingStats(count: 280))
        let items = Analysis.attention(clients: [weak, slow, roamer], hotspots: [hotspot], thresholds: Thresholds())
        #expect(items.map(\.client.id) == ["slow", "roamer", "weak"])
        #expect(items.first?.reason == .lowExperience(60))
    }

    @Test func roamingHotspotsUseDailyRate() {
        let clients = [Fixtures.client("busy"), Fixtures.client("calm")]
        let history = Fixtures.history(roaming: ["busy": RoamingStats(count: 273), "calm": RoamingStats(count: 14)])
        let hotspots = Analysis.roamingHotspots(clients: clients, history: history, thresholds: Thresholds())
        #expect(hotspots.map(\.client.id) == ["busy"])
        #expect(hotspots.first?.perDay == 39)
    }

    @Test func nightPatternPointsAtISP() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let alerts = [0, 2, 2, 10, 15].map { Fixtures.event(key: "ISP_HIGH_LATENCY_2", hour: $0, calendar: calendar) }
        let text = Analysis.latencyPattern(alerts: alerts, calendar: calendar)
        #expect(text?.hasPrefix("3 of 5 spikes") == true)
        #expect(Analysis.latencyPattern(alerts: Array(alerts.suffix(2)), calendar: calendar) == nil)
    }

    @Test func clientSearchMatchesAndSortsByTraffic() {
        let clients = [
            Fixtures.client("Kitchen Hub", throughput: 10),
            Fixtures.client("MacBook", throughput: 500),
            Fixtures.client("Mac mini", wired: true, throughput: 100),
        ]
        #expect(Analysis.clients(clients, matching: "mac", wired: nil).map(\.name) == ["MacBook", "Mac mini"])
        #expect(Analysis.clients(clients, matching: "", wired: true).map(\.name) == ["Mac mini"])
    }

    @Test func wifiNetworkStatus() throws {
        let wlans = try Fixtures.decode([WLANDTO].self, """
        [{"_id":"1","name":"Home","enabled":true,"wlan_bands":["5g","2g"],"wpa3_support":true,"networkconf_id":"lan"},
         {"_id":"2","name":"Spare","enabled":true,"wlan_bands":["2g"],"networkconf_id":"lan"},
         {"_id":"3","name":"Off","enabled":false,"wlan_bands":["2g"]}]
        """)
        let networks = try Fixtures.decode([NetworkConfDTO].self, #"[{"_id":"lan","name":"Default"}]"#)
        let summaries = Analysis.wifiNetworks(
            history: Fixtures.history(wlans: wlans, networks: networks),
            clients: [Fixtures.client("a", satisfaction: 70, ssid: "Home")],
            thresholds: Thresholds()
        )
        #expect(summaries.map(\.name) == ["Home", "Spare"])
        #expect(summaries[0].status == .struggling(lowestSatisfaction: 70))
        #expect(summaries[0].bands == [.ghz24, .ghz5])
        #expect(summaries[1].status == .unused)
    }
}
