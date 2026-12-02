import Foundation

extension Track {
    /// The track with `piece` added, or nil when the piece rules do not allow it there.
    public func adding(_ piece: PlacedPiece) -> Track? {
        var copy = self
        copy.pieces.append(piece)
        return (try? copy.validate()) == nil ? nil : copy
    }

    /// Index of the piece covering `cell`: a terrain piece in any lane, otherwise the surface piece
    /// in `lane`, otherwise any surface piece on that cell.
    public func pieceIndex(atCell cell: Int, lane: Int) -> Int? {
        let here = pieces.indices.filter { cell >= pieces[$0].cell && cell < pieces[$0].endCell }
        return here.first { pieces[$0].kind.isTerrain } ?? here.first { pieces[$0].lane == lane } ?? here.first
    }
}

/// A player-built track with its name.
public struct SavedTrack: Codable, Equatable, Sendable {
    public let id: Int
    public var name: String
    public var track: Track
    /// The player's fastest finish on this layout; forgotten when the layout changes.
    public var best: Double?
    /// Nil on tracks saved before sceneries could be chosen; they look like the first cup race.
    public var scenery: Scenery?
}

/// The player's own tracks, a few at most.
public struct TrackLibrary: Codable, Equatable, Sendable {
    public enum Length: Int, CaseIterable, Sendable {
        case short = 80, medium = 160, long = 260
    }

    public static let maxTracks = 6
    public static let maxNameLength = 10

    /// A name as the game can show it: capitals, digits, spaces and dashes, no longer than
    /// `maxNameLength`. Nil when nothing usable is left.
    public static func cleanName(_ raw: String) -> String? {
        let allowed = raw.uppercased().filter { ("A"..."Z").contains($0) || ("0"..."9").contains($0) || $0 == " " || $0 == "-" }
        let words = allowed.split(separator: " ", omittingEmptySubsequences: true).joined(separator: " ")
        let name = String(words.prefix(maxNameLength)).trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? nil : name
    }
    public private(set) var tracks: [SavedTrack] = []
    /// The number the next new track is named with; never reused.
    private var nextNumber = 1

    public init() {}

    public var isFull: Bool { tracks.count >= TrackLibrary.maxTracks }

    /// Adds an empty track of the given length; nil when the library is full.
    public mutating func create(_ length: Length) -> SavedTrack? {
        guard !isFull else { return nil }
        let saved = SavedTrack(id: nextNumber, name: "TRACK \(nextNumber)",
                               track: Track(lengthCells: length.rawValue, pieces: []))
        nextNumber += 1
        tracks.append(saved)
        return saved
    }

    /// Stores a changed layout for the track with `id`; an invalid layout is refused.
    @discardableResult
    public mutating func save(_ track: Track, id: Int) -> Bool {
        guard let index = tracks.firstIndex(where: { $0.id == id }), (try? track.validate()) != nil else { return false }
        if tracks[index].track != track { tracks[index].best = nil }
        tracks[index].track = track
        return true
    }

    /// Gives the track with `id` a new name, cleaned by `cleanName`; false when nothing usable was typed.
    @discardableResult
    public mutating func rename(id: Int, to raw: String) -> Bool {
        guard let index = tracks.firstIndex(where: { $0.id == id }), let name = TrackLibrary.cleanName(raw) else { return false }
        tracks[index].name = name
        return true
    }

    /// Moves the track with `id` on to the next scenery and returns it.
    @discardableResult
    public mutating func nextScenery(id: Int) -> Scenery? {
        guard let index = tracks.firstIndex(where: { $0.id == id }) else { return nil }
        let next = (tracks[index].scenery ?? .sunset).next
        tracks[index].scenery = next
        return next
    }

    /// Whether a ride on `track` counts for the saved track `id`: only the saved layout keeps a best time.
    public func keepsBest(id: Int, on track: Track) -> Bool {
        tracks.contains { $0.id == id && $0.track == track }
    }

    /// Notes a finish time on the saved layout; true when it is the new best.
    @discardableResult
    public mutating func record(_ time: Double, id: Int, on track: Track) -> Bool {
        guard let index = tracks.firstIndex(where: { $0.id == id && $0.track == track }) else { return false }
        if let best = tracks[index].best, best <= time { return false }
        tracks[index].best = time
        return true
    }

    public mutating func delete(id: Int) {
        tracks.removeAll { $0.id == id }
    }
}
