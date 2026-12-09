import Foundation
import Testing
@testable import LANscape

@Suite("Decoding and mapping controller responses")
struct DecodingTests {
    @Test("Radio channel may be \"auto\" or a number; live stats win")
    func deviceRadios() throws {
        let device = try Fixtures.decode(DeviceDTO.self, """
        {"mac":"aa","name":"AC Pro","model":"U7PG2","type":"uap","state":1,"num_sta":1,
         "radio_table":[{"name":"wifi0","radio":"ng","channel":"auto","ht":"20"},
                        {"name":"wifi1","radio":"na","channel":36,"ht":80}],
         "radio_table_stats":[{"name":"wifi0","channel":11,"bw":20,"cu_total":52,"num_sta":1},
                              {"name":"wifi1","channel":36,"bw":80,"num_sta":0}]}
        """)
        let mapped = Mapper.device(device)
        #expect(mapped.kind == .accessPoint)
        #expect(mapped.model == "AC Pro")
        #expect(mapped.radio(.ghz24)?.channel == 11)
        #expect(mapped.radio(.ghz24)?.isAutoChannel == true)
        #expect(mapped.radio(.ghz5)?.occupiedChannels == [36, 40, 44, 48])
    }

    @Test func liveSnapshotFromHealth() throws {
        let health = try Fixtures.decode([HealthSubsystem].self, """
        [{"subsystem":"wan","status":"ok","isp_name":"Example ISP","rx_bytes-r":1000,"tx_bytes-r":500},
         {"subsystem":"www","status":"ok","latency":9,"uptime":100,"xput_down":518.0,"xput_up":53.0}]
        """)
        let live = Mapper.live(sysInfo: nil, health: health, devices: [], clients: [])
        #expect(live.internet.isUp)
        #expect(live.internet.ispName == "Example ISP")
        #expect(live.internet.latencyMs == 9)
        #expect(live.internet.downloadBps == 8000)
    }

    @Test func unknownClientNameFallsBackToVendor() throws {
        let client = try Fixtures.decode(ClientDTO.self, #"{"mac":"00:11:22:33:44:55","oui":"Sonos","is_wired":false,"radio":"na","radio_proto":"ax","satisfaction":-1}"#)
        let mapped = Mapper.client(client, deviceNames: [:])
        #expect(mapped.name == "Sonos 44:55")
        #expect(mapped.wifiGeneration == "Wi-Fi 6")
        #expect(mapped.satisfaction == nil)
    }

    @Test("Event templates are filled from parameters; unknown tokens are dropped")
    func eventRendering() throws {
        let event = try Fixtures.decode(EventDTO.self, """
        {"id":"1","key":"AP_CHANGED_CHANNELS","category":"UNIFI_DEVICES","subcategory":"SYSTEM_WIFI","timestamp":1796794554368,
         "title_raw":"AP Channel Change","message_raw":"{DEVICE} moved to channel {CHANNEL} from {PREVIOUS_CHANNEL}.{MISSING}",
         "parameters":{"DEVICE":{"id":"aa","name":"Family"},"CHANNEL":{"id":"100","name":"100"},"PREVIOUS_CHANNEL":{"name":44}}}
        """)
        let mapped = Mapper.event(event)
        #expect(mapped.message == "Family moved to channel 100 from 44.")
        #expect(mapped.kind == .wifi)
    }

    @Test func malformedParametersDontDropTheEvent() throws {
        let event = try Fixtures.decode(EventDTO.self, #"{"id":"1","key":"X","timestamp":0,"parameters":"oops"}"#)
        #expect(event.parameters == nil)
    }

    @Test func roamingSummary() throws {
        let events = try Fixtures.decode([EventDTO].self, """
        [{"id":"1","key":"CLIENT_ROAMED_2","timestamp":0,"parameters":{"CLIENT":{"id":"mac1"},"DEVICE_FROM":{"name":"Living"},"DEVICE_TO":{"name":"Family"},"PREVIOUS_SIGNAL_STRENGTH":{"name":"-74"}}},
         {"id":"2","key":"CLIENT_ROAMED_2","timestamp":0,"parameters":{"CLIENT":{"id":"mac1"},"DEVICE_FROM":{"name":"Family"},"DEVICE_TO":{"name":"Living"},"PREVIOUS_SIGNAL_STRENGTH":{"name":"-76"}}},
         {"id":"3","key":"CLIENT_ROAMED_2","timestamp":0,"parameters":{"CLIENT":{"id":"mac2"},"DEVICE_FROM":{"name":"Office"},"DEVICE_TO":{"name":"Living"}}}]
        """)
        let stats = RoamingStats.summarise(events)
        #expect(stats["mac1"]?.count == 2)
        #expect(stats["mac1"]?.mostCommonPair?.0 == "Family")
        #expect(stats["mac1"]?.mostCommonPair?.1 == "Living")
        #expect(stats["mac1"]?.typicalSignal == -74)
        #expect(stats["mac2"]?.typicalSignal == nil)
    }

    @Test("Config normalises a bare IP to an https base URL")
    func configURL() {
        let config = UniFiConfig(host: " 192.168.1.1 ", site: "default", apiKey: "k")
        #expect(config.baseURL?.absoluteString == "https://192.168.1.1")
        #expect(UniFiConfig(host: "", site: "default", apiKey: "k").isComplete == false)
    }
}
