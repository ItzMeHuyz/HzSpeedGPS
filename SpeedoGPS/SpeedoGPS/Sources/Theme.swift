import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

struct Theme {
    let title: String
    let speed: Color      // số tốc độ + KM/H
    let label: Color      // nhãn MAX SPEED, ODOMETER...
    let value: Color      // giá trị nhỏ
    let clock: Color      // đồng hồ
    let isCyber: Bool
    var outline: Color { speed.opacity(0.55) }
}

enum ThemeID: String, CaseIterable, Identifiable {
    case green, yellow, blue, red, white
    var id: String { rawValue }

    var theme: Theme {
        switch self {
        case .green:
            return Theme(title: "ĐEN - XANH LÁ", speed: Color(hex: 0x8CFF1A), label: Color(hex: 0x8CFF1A),
                         value: Color(hex: 0x8CFF1A), clock: Color(hex: 0x2F5BFF), isCyber: false)
        case .yellow:
            return Theme(title: "VÀNG - ĐEN", speed: Color(hex: 0xFFD400), label: Color(hex: 0xFFD400),
                         value: Color(hex: 0xFFD400), clock: Color(hex: 0x2F7BFF), isCyber: false)
        case .blue:
            return Theme(title: "ĐEN - XANH DƯƠNG", speed: Color(hex: 0x00B7FF), label: Color(hex: 0x00B7FF),
                         value: Color(hex: 0x1E90FF), clock: Color(hex: 0xFF2020), isCyber: false)
        case .red:
            return Theme(title: "ĐEN - ĐỎ (CYBERPUNK)", speed: Color(hex: 0xFF1A1A), label: Color(hex: 0xFF2BB5),
                         value: Color(hex: 0xFF2BB5), clock: Color(hex: 0x19FF3C), isCyber: true)
        case .white:
            return Theme(title: "TRẮNG - ĐEN", speed: Color(hex: 0xE0E0E0), label: .white,
                         value: .white, clock: Color(hex: 0x2F7BFF), isCyber: false)
        }
    }
}

// MARK: - Fonts
enum AppFont {
    static func sans(_ size: CGFloat, _ weight: Weight = .regular) -> Font {
        .custom(weight.rawValue, fixedSize: size)
    }
    enum Weight: String { case regular = "GoogleSans-Regular", medium = "GoogleSans-Medium", bold = "GoogleSans-Bold" }

    static func label(_ size: CGFloat) -> Font { .custom("DVNFredoka-Bold", fixedSize: size) }
    static func digital(_ size: CGFloat) -> Font { .custom("Digital-7", fixedSize: size) }
}

enum DigitFont: String, CaseIterable, Identifiable {
    case digital7, dream
    var id: String { rawValue }
    var title: String { self == .digital7 ? "Digital-7" : "Digital Dream" }
    var psName: String { self == .digital7 ? "Digital-7" : "DigitaldreamNarrow" }
    func font(_ size: CGFloat) -> Font { .custom(psName, fixedSize: size) }
}

enum MapSource: String, CaseIterable, Identifiable {
    case apple, google
    var id: String { rawValue }
    var title: String { self == .apple ? "Apple Maps" : "Google Maps" }
}
