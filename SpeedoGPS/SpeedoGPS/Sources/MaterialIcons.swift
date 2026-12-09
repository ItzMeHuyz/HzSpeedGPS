import SwiftUI

// Google Material Icons (Apache 2.0) – path SVG 24x24, vẽ trực tiếp bằng SwiftUI.
enum Icon {
    static let settings = "M19.14 12.94c.04-.3.06-.61.06-.94 0-.32-.02-.64-.07-.94l2.03-1.58a.49.49 0 0 0 .12-.61l-1.92-3.32a.488.488 0 0 0-.59-.22l-2.39.96c-.5-.38-1.03-.7-1.62-.94l-.36-2.54a.484.484 0 0 0-.48-.41h-3.84c-.24 0-.43.17-.47.41l-.36 2.54c-.59.24-1.13.57-1.62.94l-2.39-.96c-.22-.08-.47 0-.59.22L2.74 8.87c-.12.21-.08.47.12.61l2.03 1.58c-.05.3-.09.63-.09.94s.02.64.07.94l-2.03 1.58a.49.49 0 0 0-.12.61l1.92 3.32c.12.22.37.29.59.22l2.39-.96c.5.38 1.03.7 1.62.94l.36 2.54c.05.24.24.41.48.41h3.84c.24 0 .44-.17.47-.41l.36-2.54c.59-.24 1.13-.56 1.62-.94l2.39.96c.22.08.47 0 .59-.22l1.92-3.32c.12-.22.07-.47-.12-.61l-2.01-1.58zM12 15.6c-1.98 0-3.6-1.62-3.6-3.6s1.62-3.6 3.6-3.6 3.6 1.62 3.6 3.6-1.62 3.6-3.6 3.6z"
    static let close = "M19 6.41L17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z"
    static let stop = "M6 6h12v12H6z"
    static let record = "M12 4a8 8 0 1 0 0 16a8 8 0 1 0 0-16z"
    static let delete = "M6 19c0 1.1.9 2 2 2h8c1.1 0 2-.9 2-2V7H6v12zM19 4h-3.5l-1-1h-5l-1 1H5v2h14V4z"
    static let share = "M18 16.08c-.76 0-1.44.3-1.96.77L8.91 12.7c.05-.23.09-.46.09-.7s-.04-.47-.09-.7l7.05-4.11c.54.5 1.25.81 2.04.81 1.66 0 3-1.34 3-3s-1.34-3-3-3-3 1.34-3 3c0 .24.04.47.09.7L8.04 9.81C7.5 9.31 6.79 9 6 9c-1.66 0-3 1.34-3 3s1.34 3 3 3c.79 0 1.5-.31 2.04-.81l7.12 4.16c-.05.21-.08.43-.08.65 0 1.61 1.31 2.92 2.92 2.92 1.61 0 2.92-1.31 2.92-2.92s-1.31-2.92-2.92-2.92z"
}

struct MIcon: View {
    let d: String
    var color: Color = .white
    var size: CGFloat = 24
    var body: some View {
        SVGShape(d: d)
            .fill(color, style: FillStyle(eoFill: true))
            .frame(width: size, height: size)
    }
}

struct SVGShape: Shape {
    let d: String
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        return SVGPath.parse(d)
            .applying(CGAffineTransform(scaleX: s, y: s))
            .offsetBy(dx: rect.minX, dy: rect.minY)
    }
}

// Bộ đọc path SVG tối giản (M L H V C S A Z, hoa + thường)
enum SVGPath {
    private enum Tok { case cmd(Character), num(CGFloat) }

    private static func tokenize(_ s: String) -> [Tok] {
        let c = Array(s)
        var out: [Tok] = []
        var i = 0
        while i < c.count {
            let ch = c[i]
            if ch.isLetter { out.append(.cmd(ch)); i += 1; continue }
            if ch == "-" || ch == "+" || ch == "." || ch.isNumber {
                var j = i
                if c[j] == "-" || c[j] == "+" { j += 1 }
                while j < c.count, c[j].isNumber { j += 1 }
                if j < c.count, c[j] == "." {
                    j += 1
                    while j < c.count, c[j].isNumber { j += 1 }
                }
                if let v = Double(String(c[i..<j])) { out.append(.num(CGFloat(v))) }
                i = max(j, i + 1)
                continue
            }
            i += 1
        }
        return out
    }

    static func parse(_ d: String) -> Path {
        let t = tokenize(d)
        var path = Path()
        var cur = CGPoint.zero, start = CGPoint.zero
        var lastC: CGPoint? = nil
        var cmd: Character = "M"
        var i = 0

        func isNum(_ k: Int) -> Bool { if k < t.count, case .num = t[k] { return true }; return false }
        func n() -> CGFloat { if case .num(let v) = t[i] { i += 1; return v }; i += 1; return 0 }

        while i < t.count {
            if case .cmd(let c) = t[i] {
                cmd = c; i += 1
                if c == "z" || c == "Z" { path.closeSubpath(); cur = start; lastC = nil; continue }
            }
            guard i < t.count, isNum(i) else { continue }
            let rel = cmd.isLowercase
            let ox = rel ? cur.x : 0, oy = rel ? cur.y : 0
            switch cmd {
            case "M", "m":
                let p = CGPoint(x: ox + n(), y: oy + n())
                path.move(to: p); cur = p; start = p; lastC = nil
                cmd = rel ? "l" : "L"
            case "L", "l":
                let p = CGPoint(x: ox + n(), y: oy + n())
                path.addLine(to: p); cur = p; lastC = nil
            case "H", "h":
                let p = CGPoint(x: ox + n(), y: cur.y)
                path.addLine(to: p); cur = p; lastC = nil
            case "V", "v":
                let p = CGPoint(x: cur.x, y: oy + n())
                path.addLine(to: p); cur = p; lastC = nil
            case "C", "c":
                let c1 = CGPoint(x: ox + n(), y: oy + n())
                let c2 = CGPoint(x: ox + n(), y: oy + n())
                let p = CGPoint(x: ox + n(), y: oy + n())
                path.addCurve(to: p, control1: c1, control2: c2); cur = p; lastC = c2
            case "S", "s":
                let c1 = lastC.map { CGPoint(x: 2 * cur.x - $0.x, y: 2 * cur.y - $0.y) } ?? cur
                let c2 = CGPoint(x: ox + n(), y: oy + n())
                let p = CGPoint(x: ox + n(), y: oy + n())
                path.addCurve(to: p, control1: c1, control2: c2); cur = p; lastC = c2
            case "A", "a":
                let rx = n(), ry = n(), rot = n(), la = n(), sw = n()
                let p = CGPoint(x: ox + n(), y: oy + n())
                arc(&path, from: cur, rx: rx, ry: ry, rot: rot, large: la != 0, sweep: sw != 0, to: p)
                cur = p; lastC = nil
            default:
                i += 1
            }
        }
        return path
    }

    private static func arc(_ path: inout Path, from p0: CGPoint, rx rx0: CGFloat, ry ry0: CGFloat,
                            rot: CGFloat, large: Bool, sweep: Bool, to p1: CGPoint) {
        var rx = abs(rx0), ry = abs(ry0)
        if p0 == p1 { return }
        if rx == 0 || ry == 0 { path.addLine(to: p1); return }
        let phi = rot * .pi / 180, cp = cos(phi), sp = sin(phi)
        let dx = (p0.x - p1.x) / 2, dy = (p0.y - p1.y) / 2
        let x1 = cp * dx + sp * dy, y1 = -sp * dx + cp * dy
        let lam = (x1 * x1) / (rx * rx) + (y1 * y1) / (ry * ry)
        if lam > 1 { let s = sqrt(lam); rx *= s; ry *= s }
        let num = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1
        let den = rx * rx * y1 * y1 + ry * ry * x1 * x1
        var coef = sqrt(max(0, num / den))
        if large == sweep { coef = -coef }
        let cxp = coef * rx * y1 / ry, cyp = -coef * ry * x1 / rx
        let cx = cp * cxp - sp * cyp + (p0.x + p1.x) / 2
        let cy = sp * cxp + cp * cyp + (p0.y + p1.y) / 2
        let th1 = atan2((y1 - cyp) / ry, (x1 - cxp) / rx)
        let th2 = atan2((-y1 - cyp) / ry, (-x1 - cxp) / rx)
        var dth = th2 - th1
        if sweep && dth < 0 { dth += 2 * .pi } else if !sweep && dth > 0 { dth -= 2 * .pi }
        let segs = Int(ceil(abs(dth) / (.pi / 2)))
        let delta = dth / CGFloat(segs)
        let k = 4 / 3 * tan(delta / 4)
        func map(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: cx + rx * x * cp - ry * y * sp, y: cy + rx * x * sp + ry * y * cp)
        }
        var th = th1
        for _ in 0..<segs {
            let c1 = cos(th), s1 = sin(th)
            let t2 = th + delta
            let c2 = cos(t2), s2 = sin(t2)
            path.addCurve(to: map(c2, s2),
                          control1: map(c1 - k * s1, s1 + k * c1),
                          control2: map(c2 + k * s2, s2 - k * c2))
            th = t2
        }
    }
}
