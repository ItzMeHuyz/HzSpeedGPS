import SwiftUI
import UIKit

final class AppSettings: ObservableObject {
    private let d = UserDefaults.standard

    @Published var themeID: ThemeID { didSet { d.set(themeID.rawValue, forKey: "theme") } }
    @Published var keepScreenOn: Bool { didSet { d.set(keepScreenOn, forKey: "keepOn"); applyIdleTimer() } }
    @Published var use24h: Bool { didSet { d.set(use24h, forKey: "use24h") } }
    @Published var showMap: Bool { didSet { d.set(showMap, forKey: "showMap") } }
    @Published var mapSource: MapSource { didSet { d.set(mapSource.rawValue, forKey: "mapSource") } }
    @Published var digitFont: DigitFont { didSet { d.set(digitFont.rawValue, forKey: "digitFont") } }

    init() {
        themeID = ThemeID(rawValue: d.string(forKey: "theme") ?? "") ?? .green
        keepScreenOn = d.object(forKey: "keepOn") as? Bool ?? true
        use24h = d.object(forKey: "use24h") as? Bool ?? true
        showMap = d.object(forKey: "showMap") as? Bool ?? true
        mapSource = MapSource(rawValue: d.string(forKey: "mapSource") ?? "") ?? .apple
        digitFont = DigitFont(rawValue: d.string(forKey: "digitFont") ?? "") ?? .digital7
    }

    var theme: Theme { themeID.theme }

    func applyIdleTimer() {
        UIApplication.shared.isIdleTimerDisabled = keepScreenOn
    }
}

func fmt(_ v: Double, _ decimals: Int = 1) -> String {
    String(format: "%.\(decimals)f", v).replacingOccurrences(of: ".", with: ",")
}

func fmtDuration(_ t: TimeInterval) -> String {
    let s = Int(max(0, t))
    return String(format: "%02d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
}
