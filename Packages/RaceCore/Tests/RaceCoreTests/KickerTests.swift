import Testing
import Foundation
@testable import RaceCore

struct KickerTests {
    /// A long flat run-up, a kicker at cell 40, and a long flat run-out.
    let track = Track(lengthCells: 120, pieces: [.init(kind: .kicker, cell: 40)])
    let lipX = 40 * Track.cellWidth + 0.65 * 2 * Track.cellWidth

    /// Rides at the kicker (boosting or not), then leans back in the air for `hold` seconds and lets go.
    /// Returns the race once the bike is back on the ground or has crashed, and the time in the air.
    func jump(boost: Bool, hold: Double, lean: Double = -1) -> (race: Race, air: Double, peak: Double, from: Double) {
        var start = BikeState(); start.x = 100
        var r = Race(track: track, bike: start)
        var air = 0.0, peak = 0.0, from = 0.0, flew = false
        for _ in 0..<1200 {
            let flying = r.bike.phase == .airborne
            if flying && !flew { from = r.bike.x }
            if flying { flew = true; air += Race.dt; peak = max(peak, r.bike.y) }
            if flew && !flying { break }
            // Boost only for the last stretch, so the engine is hot but not stalled at the lip, and
            // not in the air (it would only heat the engine there).
            let nearLip = r.bike.x > lipX - 60
            r.step(.init(gas: true, boost: boost && nearLip && !flying, lean: flying && air < hold ? lean : 0))
        }
        return (r, air, peak, from)
    }

    @Test func shapeRisesToASteepLipAndDropsBehindIt() {
        let t = Terrain(track: track)
        #expect(t.height(at: 160) == 0)
        #expect(abs(t.height(at: lipX) - 3) < 1e-9)
        #expect(t.height(at: 168) < 1e-9)
        let lip = t.slope(at: lipX - 0.01) * 180 / .pi
        #expect(lip > 47 && lip < 51)
        #expect(t.slope(at: 162) < t.slope(at: 164))            // steepens all the way up
        #expect(t.slope(at: lipX + 0.5) < 0)
    }

    @Test func boostedJumpLeavesTheLipAndFliesLongEnoughToFlip() {
        let j = jump(boost: true, hold: 0, lean: 0)
        #expect(abs(j.from - lipX) < 0.6)
        #expect(j.air > 2.2 && j.air < 2.5)
        #expect(j.peak > 13 && j.peak < 17)
    }

    @Test func backflipWithBoostLandsCleanAndCoolsTheEngine() {
        let j = jump(boost: true, hold: 2.17)
        #expect(j.race.bike.phase == .grounded)
        #expect(j.race.bike.flips == 1)
        #expect(j.race.bike.heat == 0)
        #expect(j.race.bike.speed > 18)                          // the forward part of the launch speed
    }

    @Test func backflipLetGoEarlyLandsSloppyAndCoolsHalf() {
        // Without a flip the same jump leaves this much heat (it drains in the air either way).
        let hot = jump(boost: true, hold: 0, lean: 0).race.bike.heat
        #expect(hot > 0.1)
        let j = jump(boost: true, hold: 1.95)
        #expect(j.race.bike.phase == .grounded)
        #expect(j.race.bike.flips == 1)
        #expect(j.race.bike.speed < 13)                          // a sloppy landing loses speed
        #expect(abs(j.race.bike.heat - hot / 2) < 0.01)
    }

    @Test func noFlipAtNormalSpeed() {
        let plain = jump(boost: false, hold: 0, lean: 0)
        #expect(plain.air > 1.4 && plain.air < 1.8)
        for hold in stride(from: 1.2, through: 2.0, by: 0.05) {
            let j = jump(boost: false, hold: hold)
            #expect(j.race.bike.flips == 0)
            if case .crashed = j.race.bike.phase {} else { Issue.record("flip survived at normal speed, hold \(hold)") }
        }
    }

    @Test func plainJumpNeedsTheNoseBroughtDown() {
        let nothing = jump(boost: false, hold: 0, lean: 0)
        if case .crashed = nothing.race.bike.phase {} else { Issue.record("landing nose-up should crash") }
        let corrected = jump(boost: false, hold: 0.33, lean: 1)
        #expect(corrected.race.bike.phase == .grounded)
        #expect(corrected.race.bike.flips == 0)
        #expect(corrected.race.bike.speed > 12)
    }

    @Test func smallAirTurnsAreNotFlips() {
        var b = BikeState(); b.x = 100; b.y = 30; b.vx = 16; b.phase = .airborne
        var r = Race(track: Track(lengthCells: 400, pieces: []), bike: b)
        for i in 0..<400 where r.bike.phase == .airborne { r.step(.init(lean: i < 48 ? -1 : i < 96 ? 1 : 0)) }
        #expect(r.bike.phase == .grounded)
        #expect(r.bike.flips == 0)
        #expect(r.bike.airSpin == 0)
    }

    @Test func rivalsRideTheKickerWithoutCrashing() {
        for skill in [Rival.Skill.rookie, .steady, .sharp] {
            for seed in 1...20 {
                var r = Race(track: track, rivals: 1)
                var rival = Rival(skill: skill, seed: UInt64(seed))
                var crashed = false
                for _ in 0..<3600 where !r.bikes[1].finished {
                    r.step([RiderInput(), rival.input(for: 1, in: r)])
                    if case .crashed = r.bikes[1].phase { crashed = true }
                }
                #expect(r.bikes[1].finished)
                #expect(!crashed, "\(skill) seed \(seed)")
            }
        }
    }
}
