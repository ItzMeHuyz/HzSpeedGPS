import Foundation
import CoreLocation

final class SpeedService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var speedKmh = 0.0
    @Published var maxKmh: Double
    @Published var avgKmh = 0.0
    @Published var tripKm: Double
    @Published var odoKm: Double
    @Published var accuracy: Double? = nil
    @Published var status: CLAuthorizationStatus = .notDetermined

    // Ghi hành trình
    @Published var isRecording = false
    @Published var recCoords: [CLLocationCoordinate2D] = []
    @Published var recDistanceKm = 0.0
    @Published var recStart: Date? = nil

    private let lm = CLLocationManager()
    private let d = UserDefaults.standard
    private var movingTime: TimeInterval
    private var lastLoc: CLLocation?
    private var lastUpdate = Date.distantPast
    private var recPoints: [TrackPoint] = []
    private var lastRecLoc: CLLocation?
    private var recMax = 0.0
    private var started = false
    private var timer: Timer?

    override init() {
        maxKmh = d.double(forKey: "maxKmh")
        tripKm = d.double(forKey: "tripKm")
        odoKm = d.double(forKey: "odoKm")
        movingTime = d.double(forKey: "movingTime")
        super.init()
        recomputeAvg()
        lm.delegate = self
        lm.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        lm.distanceFilter = kCLDistanceFilterNone
        lm.activityType = .otherNavigation
        lm.pausesLocationUpdatesAutomatically = false
        lm.allowsBackgroundLocationUpdates = true          // cần UIBackgroundModes = location
        lm.showsBackgroundLocationIndicator = true
    }

    func start() {
        status = lm.authorizationStatus
        if status == .notDetermined { lm.requestWhenInUseAuthorization() }
        if status == .authorizedWhenInUse || status == .authorizedAlways { lm.startUpdatingLocation() }
        guard !started else { return }
        started = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            // mất tín hiệu > 4s thì về 0
            if Date().timeIntervalSince(self.lastUpdate) > 4, self.speedKmh != 0 { self.speedKmh = 0 }
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        status = manager.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways { manager.startUpdatingLocation() }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        for loc in locations { handle(loc) }
    }

    private func handle(_ loc: CLLocation) {
        guard loc.horizontalAccuracy >= 0, loc.horizontalAccuracy <= 65 else { return }
        guard abs(loc.timestamp.timeIntervalSinceNow) < 10 else { return }
        accuracy = loc.horizontalAccuracy
        lastUpdate = Date()

        var v = loc.speed
        if v < 0, let last = lastLoc {           // không có speed -> tự tính
            let dt = loc.timestamp.timeIntervalSince(last.timestamp)
            if dt > 0 { v = loc.distance(from: last) / dt }
        }
        if v < 0.6 { v = 0 }                      // < ~2 km/h coi như đứng yên
        let kmh = v * 3.6
        speedKmh = kmh

        if kmh > maxKmh, loc.horizontalAccuracy <= 30, kmh < 400 { maxKmh = kmh }

        if let last = lastLoc {
            let dt = loc.timestamp.timeIntervalSince(last.timestamp)
            if dt > 0, dt < 30, v > 0 {
                let dist = loc.distance(from: last)
                if dist >= 1 {
                    tripKm += dist / 1000
                    odoKm += dist / 1000
                    movingTime += dt
                }
            }
        }
        lastLoc = loc
        recomputeAvg()
        persist()

        if isRecording { record(loc, kmh: kmh) }
    }

    private func record(_ loc: CLLocation, kmh: Double) {
        guard loc.horizontalAccuracy <= 40 else { return }
        if let l = lastRecLoc {
            let dist = loc.distance(from: l)
            guard dist >= 3 else { return }
            recDistanceKm += dist / 1000
        }
        lastRecLoc = loc
        recMax = max(recMax, kmh)
        recPoints.append(TrackPoint(lat: loc.coordinate.latitude, lon: loc.coordinate.longitude,
                                    alt: loc.altitude, t: loc.timestamp.timeIntervalSince1970, spd: kmh))
        recCoords.append(loc.coordinate)
    }

    func startRecording() {
        recPoints = []; recCoords = []; recDistanceKm = 0; recMax = 0
        lastRecLoc = nil; recStart = Date(); isRecording = true
        if let l = lastLoc { record(l, kmh: speedKmh) }
    }

    func stopRecording() -> Track? {
        isRecording = false
        defer { recCoords = []; recPoints = []; recStart = nil; lastRecLoc = nil }
        guard recPoints.count >= 2, let s = recStart else { return nil }
        return Track(start: s, end: Date(), distanceKm: recDistanceKm, maxKmh: recMax, points: recPoints)
    }

    // MARK: số liệu
    private func recomputeAvg() {
        avgKmh = movingTime > 5 ? tripKm / (movingTime / 3600) : 0
    }

    private func persist() {
        d.set(maxKmh, forKey: "maxKmh"); d.set(tripKm, forKey: "tripKm")
        d.set(odoKm, forKey: "odoKm"); d.set(movingTime, forKey: "movingTime")
    }

    func resetTrip() { tripKm = 0; maxKmh = 0; movingTime = 0; recomputeAvg(); persist() }
    func resetOdo() { odoKm = 0; persist() }
}
