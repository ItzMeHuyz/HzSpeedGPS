import SwiftUI

/// Nền Cyberpunk cho theme ĐEN - ĐỎ.
/// Muốn dùng ảnh riêng: thêm ảnh tên "cyber_bg" vào Assets.xcassets, app sẽ tự dùng.
struct CyberBackground: View {
    var body: some View {
        if let ui = UIImage(named: "cyber_bg") {
            Image(uiImage: ui).resizable().scaledToFill().opacity(0.75).clipped()
        } else {
            procedural
        }
    }

    private var procedural: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                LinearGradient(colors: [Color(hex: 0x06070B), Color(hex: 0x12151C)],
                               startPoint: .top, endPoint: .bottom)
                // sọc chéo
                Stripes()
                    .stroke(Color.white.opacity(0.06), lineWidth: 5)
                    .frame(width: w * 0.85, height: h * 0.55)
                    .position(x: w * 0.55, y: h * 0.5)
                // khối "7" lớn
                SevenShape().fill(Color(hex: 0xCFE3EE).opacity(0.55))
                    .frame(width: w * 0.62, height: h * 0.62)
                    .position(x: w * 0.36, y: h * 0.62)
                SevenShape().stroke(Color(hex: 0xFF1A1A).opacity(0.8), lineWidth: 1.2)
                    .frame(width: w * 0.62, height: h * 0.62)
                    .position(x: w * 0.36 + 8, y: h * 0.62 - 8)
                // thanh trên cùng
                Rectangle().fill(Color(hex: 0xDCEBF3).opacity(0.9))
                    .frame(width: w * 0.55, height: 12).position(x: w * 0.4, y: 24)
                Text("SUPREME")
                    .font(.system(size: 38, weight: .heavy).italic())
                    .foregroundColor(Color(hex: 0xFF1A1A).opacity(0.9))
                    .position(x: w * 0.32, y: h * 0.1)
                Text("NEON  //  RIDER")
                    .font(AppFont.sans(11, .medium)).foregroundColor(.white.opacity(0.6))
                    .position(x: w * 0.2, y: h * 0.05)
                // khối đỏ góc phải
                SevenShape().fill(Color(hex: 0xC8261F).opacity(0.85))
                    .frame(width: w * 0.2, height: h * 0.2)
                    .position(x: w * 0.88, y: h * 0.1)
                // chữ katakana dọc
                VStack(spacing: 4) {
                    ForEach(Array("スピード"), id: \.self) { ch in
                        Text(String(ch)).font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(hex: 0xFF1A1A).opacity(0.8))
                    }
                }.position(x: w * 0.93, y: h * 0.33)
                // khung ngắm
                Brackets().stroke(Color.white.opacity(0.55), lineWidth: 1.5)
                    .frame(width: w * 0.9, height: h * 0.34).position(x: w / 2, y: h * 0.25)
            }
        }
    }
}

private struct Stripes: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        var x = -r.height
        while x < r.width {
            p.move(to: CGPoint(x: x, y: r.height)); p.addLine(to: CGPoint(x: x + r.height, y: 0))
            x += 14
        }
        return p
    }
}

private struct SevenShape: Shape {
    func path(in r: CGRect) -> Path {
        let pts: [(CGFloat, CGFloat)] = [(0.12, 0), (1, 0), (1, 0.22), (0.62, 0.22),
                                         (0.28, 1), (0, 1), (0.36, 0.22), (0.12, 0.22)]
        var p = Path()
        for (i, q) in pts.enumerated() {
            let pt = CGPoint(x: r.minX + q.0 * r.width, y: r.minY + q.1 * r.height)
            i == 0 ? p.move(to: pt) : p.addLine(to: pt)
        }
        p.closeSubpath()
        return p
    }
}

private struct Brackets: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path(); let l: CGFloat = 16
        p.move(to: CGPoint(x: r.minX, y: r.minY + l)); p.addLine(to: CGPoint(x: r.minX, y: r.minY)); p.addLine(to: CGPoint(x: r.minX + l, y: r.minY))
        p.move(to: CGPoint(x: r.maxX - l, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX, y: r.minY + l))
        p.move(to: CGPoint(x: r.minX, y: r.maxY - l)); p.addLine(to: CGPoint(x: r.minX, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX + l, y: r.maxY))
        p.move(to: CGPoint(x: r.maxX - l, y: r.maxY)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - l))
        return p
    }
}
