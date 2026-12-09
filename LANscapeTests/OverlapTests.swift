import Testing
@testable import LANscape

@Suite("Channel overlaps")
struct OverlapTests {
    @Test("Different channel numbers in the same 80 MHz block still overlap")
    func sameBlockDifferentNumbers() {
        let living = Fixtures.accessPoint("Living", radios: [Fixtures.radio(.ghz5, 36)])
        let family = Fixtures.accessPoint("Family", radios: [Fixtures.radio(.ghz5, 44)])
        let overlaps = Analysis.overlaps(in: [living, family])
        #expect(overlaps.count == 1)
        #expect(overlaps.first?.sharedRange == "36–48")
    }

    @Test func separateBlocksDontOverlap() {
        let aps = [
            Fixtures.accessPoint("Living", radios: [Fixtures.radio(.ghz5, 36)]),
            Fixtures.accessPoint("Family", radios: [Fixtures.radio(.ghz5, 100)]),
            Fixtures.accessPoint("Office", radios: [Fixtures.radio(.ghz5, 149)]),
        ]
        #expect(Analysis.overlaps(in: aps).isEmpty)
    }

    @Test("2.4 GHz: same channel shares politely; nearby channels clash")
    func twoFourRules() {
        let a = Fixtures.radio(.ghz24, 6)
        #expect(!Analysis.clash(a, Fixtures.radio(.ghz24, 6)))
        #expect(Analysis.clash(a, Fixtures.radio(.ghz24, 3)))
        #expect(!Analysis.clash(a, Fixtures.radio(.ghz24, 11)))
    }

    @Test func offlineAccessPointsAreIgnored() {
        let aps = [
            Fixtures.accessPoint("Living", radios: [Fixtures.radio(.ghz5, 36)]),
            Fixtures.accessPoint("Spare", online: false, radios: [Fixtures.radio(.ghz5, 36)]),
        ]
        #expect(Analysis.overlaps(in: aps).isEmpty)
    }

    @Test("An idle radio is the first thing to turn off")
    func suggestsTurningOffIdleRadio() throws {
        let living = Fixtures.accessPoint("Living", radios: [Fixtures.radio(.ghz5, 36, clients: 6)])
        let acPro = Fixtures.accessPoint("AC Pro", radios: [Fixtures.radio(.ghz5, 36, clients: 0)])
        let overlap = try #require(Analysis.overlaps(in: [living, acPro]).first)
        let text = overlap.suggestion(allAccessPoints: [living, acPro])
        #expect(text.contains("AC Pro has no 5 GHz clients"))
    }

    @Test("Otherwise the quieter AP moves to a free DFS block")
    func suggestsFreeBlock() throws {
        let living = Fixtures.accessPoint("Living", radios: [Fixtures.radio(.ghz5, 36, clients: 6)])
        let family = Fixtures.accessPoint("Family", radios: [Fixtures.radio(.ghz5, 44, clients: 2)])
        let office = Fixtures.accessPoint("Office", radios: [Fixtures.radio(.ghz5, 149, clients: 7)])
        let all = [living, family, office]
        let overlap = try #require(Analysis.overlaps(in: all).first)
        #expect(overlap.suggestion(allAccessPoints: all) == "Move Family to channel 52 (DFS) so each access point has its own 80 MHz block.")
    }

    @Test("Overlap identity is stable regardless of AP order")
    func stableID() throws {
        let a = Fixtures.accessPoint("A", radios: [Fixtures.radio(.ghz5, 36)])
        let b = Fixtures.accessPoint("B", radios: [Fixtures.radio(.ghz5, 36)])
        let forward = try #require(Analysis.overlaps(in: [a, b]).first)
        let reverse = try #require(Analysis.overlaps(in: [b, a]).first)
        #expect(forward.id == reverse.id)
    }
}
