import Foundation

public enum BikePhase: Equatable, Sendable { case grounded, airborne, crashed(remaining: Double) }

public struct BikeState: Equatable, Sendable {
    public var x = 0.0, y = 0.0, vx = 0.0, vy = 0.0
    public var angle = 0.0                    // radians, positive = nose up
    /// Radians the front wheel is lifted above the slope while riding on the rear wheel; 0 in the air.
    public var wheelie = 0.0
    public var heat = 0.0                     // 0...1
    public var stallRemaining = 0.0           // seconds; > 0 means engine cut out
    public var phase = BikePhase.grounded
    public var finished = false
    /// Seconds from the start to crossing the finish line.
    public var finishTime: Double?
    /// 0 is the far lane (drawn highest), `Track.laneCount - 1` the near one; fractional while changing.
    public var lane = 1.0
    public var targetLane = 1
    /// Seconds before another lane change is accepted after one was refused.
    public var laneCooldown = 0.0
    /// Radians turned since leaving the ground, positive nose-up; 0 on the ground.
    public var airSpin = 0.0
    /// Flips landed without crashing since the start.
    public var flips = 0

    public var speed: Double { hypot(vx, vy) }

    public init() {}
}
