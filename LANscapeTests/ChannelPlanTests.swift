import Testing
@testable import LANscape

@Suite("Channel plan")
struct ChannelPlanTests {
    @Test("5 GHz 80 MHz channels occupy their whole block", arguments: [36, 40, 44, 48])
    func fiveGHzBlock(channel: Int) {
        #expect(ChannelPlan.occupied(band: .ghz5, channel: channel, width: 80) == [36, 40, 44, 48])
    }

    @Test func fiveGHzUpperBlock() {
        #expect(ChannelPlan.occupied(band: .ghz5, channel: 149, width: 80) == [149, 153, 157, 161])
        #expect(ChannelPlan.occupied(band: .ghz5, channel: 100, width: 80) == [100, 104, 108, 112])
    }

    @Test func fiveGHzNarrowWidths() {
        #expect(ChannelPlan.occupied(band: .ghz5, channel: 44, width: 40) == [44, 48])
        #expect(ChannelPlan.occupied(band: .ghz5, channel: 44, width: 20) == [44])
    }

    @Test func sixGHz160() {
        #expect(ChannelPlan.occupied(band: .ghz6, channel: 85, width: 160) == [65, 69, 73, 77, 81, 85, 89, 93])
        #expect(ChannelPlan.occupied(band: .ghz6, channel: 21, width: 160) == [1, 5, 9, 13, 17, 21, 25, 29])
    }

    @Test func twoFourIsSingleChannel() {
        #expect(ChannelPlan.occupied(band: .ghz24, channel: 6, width: 20) == [6])
    }

    @Test func dfsRange() {
        #expect(!ChannelPlan.isDFS(36))
        #expect(ChannelPlan.isDFS(52))
        #expect(ChannelPlan.isDFS(100))
        #expect(ChannelPlan.isDFS(144))
        #expect(!ChannelPlan.isDFS(149))
    }

    @Test func freeBlockSkipsUsedOnes() {
        let aps = [
            Fixtures.accessPoint("A", radios: [Fixtures.radio(.ghz5, 36)]),
            Fixtures.accessPoint("B", radios: [Fixtures.radio(.ghz5, 52)]),
        ]
        #expect(ChannelPlan.freeFiveGHzBlock(among: aps) == 100)
    }
}
