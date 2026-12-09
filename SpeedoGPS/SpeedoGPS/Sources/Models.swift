import Foundation
import CoreLocation

struct TrackPoint: Codable {
    var lat: Double
    var lon: Double
    var alt: Double
    var t: TimeInterval   // timeIntervalSince1970
    var spd: Double       // km/h
}

struct Track: Codable, Identifiable {
    var id = UUID()
    var start: Date
    var end: Date
    var distanceKm: Double
    var maxKmh: Double
    var points: [TrackPoint]

    var duration: TimeInterval { end.timeIntervalSince(start) }
    var avgKmh: Double { duration > 0 ? distanceKm / (duration / 3600) : 0 }
    var coords: [CLLocationCoordinate2D] {
        points.map { CLLocationCoordinate2D(latitude: $0.lat, longitude: $0.lon) }
    }
    var title: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "vi_VN")
        f.dateFormat = "dd/MM/yyyy HH:mm"
        return f.string(from: start)
    }
}

final class TrackStore: ObservableObject {
    @Published var tracks: [Track] = []
    private let dir: URL
    private let enc = JSONEncoder()
    private let dec = JSONDecoder()

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        dir = docs.appendingPathComponent("Tracks", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        load()
    }

    private func load() {
        let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? []
        tracks = files.filter { $0.pathExtension == "json" }
            .compactMap { try? dec.decode(Track.self, from: Data(contentsOf: $0)) }
            .sorted { $0.start > $1.start }
    }

    func add(_ t: Track) {
        if let data = try? enc.encode(t) {
            try? data.write(to: dir.appendingPathComponent("\(t.id.uuidString).json"), options: .atomic)
        }
        tracks.insert(t, at: 0)
    }

    func delete(_ t: Track) {
        try? FileManager.default.removeItem(at: dir.appendingPathComponent("\(t.id.uuidString).json"))
        tracks.removeAll { $0.id == t.id }
    }

    /// Xuất file GPX (dùng được với Strava, Garmin, Google Earth...)
    func gpxURL(for t: Track) -> URL? {
        let iso = ISO8601DateFormatter()
        var s = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        s += "<gpx version=\"1.1\" creator=\"Speedo GPS\" xmlns=\"http://www.topografix.com/GPX/1/1\">\n"
        s += "<trk><name>Speedo \(t.title)</name><trkseg>\n"
        for p in t.points {
            s += "<trkpt lat=\"\(p.lat)\" lon=\"\(p.lon)\"><ele>\(String(format: "%.1f", p.alt))</ele>"
            s += "<time>\(iso.string(from: Date(timeIntervalSince1970: p.t)))</time></trkpt>\n"
        }
        s += "</trkseg></trk></gpx>\n"
        let name = "Speedo-\(iso.string(from: t.start).replacingOccurrences(of: ":", with: "-")).gpx"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do { try s.write(to: url, atomically: true, encoding: .utf8); return url } catch { return nil }
    }
}
