import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var service: SpeedService
    @EnvironmentObject var store: TrackStore
    @Environment(\.presentationMode) private var pm

    @State private var confirmOdo = false
    @State private var confirmTrip = false
    @State private var share: ShareItem?
    @State private var detail: Track?

    private var th: Theme { settings.theme }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    themeSection
                    displaySection
                    mapSection
                    tripSection
                    historySection
                    Text("Speedo GPS 1.0 · Font: Google Sans, DVN Fredoka, Digital-7, Digital Dream · Icon: Google Material")
                        .font(AppFont.sans(11)).foregroundColor(.gray)
                }
                .padding(16)
            }
        }
        .sheet(item: $share) { ShareSheet(items: [$0.url]) }
        .alert(isPresented: $confirmOdo) {
            Alert(title: Text("Reset ODOMETER?"), message: Text("Tổng quãng đường sẽ về 0."),
                  primaryButton: .destructive(Text("Reset")) { service.resetOdo() },
                  secondaryButton: .cancel(Text("Huỷ")))
        }
    }

    // MARK: sections
    private var header: some View {
        HStack {
            Text("CÀI ĐẶT").font(AppFont.sans(22, .bold)).foregroundColor(th.speed)
            Spacer()
            Button { pm.wrappedValue.dismiss() } label: {
                MIcon(d: Icon.close, color: .white, size: 26).frame(width: 44, height: 44)
            }
        }
    }

    private func title(_ s: String) -> some View {
        Text(s).font(AppFont.sans(13, .medium)).foregroundColor(th.speed.opacity(0.8))
    }

    private var themeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            title("GIAO DIỆN MÀU")
            ForEach(ThemeID.allCases) { id in
                let t = id.theme
                Button { settings.themeID = id } label: {
                    HStack(spacing: 10) {
                        Rectangle().fill(t.speed).frame(width: 26, height: 14)
                        Rectangle().fill(t.clock).frame(width: 14, height: 14)
                        Text(t.title).font(AppFont.sans(15, .medium)).foregroundColor(.white)
                        Spacer()
                        if settings.themeID == id { Text("●").foregroundColor(t.speed) }
                    }
                    .padding(12)
                    .overlay(Rectangle().stroke(settings.themeID == id ? t.speed : Color.white.opacity(0.2), lineWidth: 1))
                }
            }
        }
    }

    private func toggle(_ text: String, _ binding: Binding<Bool>) -> some View {
        Toggle(isOn: binding) { Text(text).font(AppFont.sans(15)).foregroundColor(.white) }
            .toggleStyle(SwitchToggleStyle(tint: th.speed))
            .padding(12)
            .overlay(Rectangle().stroke(Color.white.opacity(0.2), lineWidth: 1))
    }

    private var displaySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            title("MÀN HÌNH")
            toggle("Giữ màn hình luôn sáng", $settings.keepScreenOn)
            toggle("Đồng hồ 24 giờ", $settings.use24h)
            toggle("Hiện bản đồ & ghi hành trình", $settings.showMap)
            picker("Font chữ số", DigitFont.allCases, $settings.digitFont) { $0.title }
        }
    }

    private var mapSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            title("NGUỒN BẢN ĐỒ")
            picker("Bản đồ", MapSource.allCases, $settings.mapSource) { $0.title }
            Text("Google Maps dùng tile công khai, không cần API key (có thể bị Google giới hạn). Apple Maps ổn định hơn và có chế độ tối.")
                .font(AppFont.sans(11)).foregroundColor(.gray)
        }
    }

    private func picker<T: Identifiable & Equatable>(_ name: String, _ items: [T], _ sel: Binding<T>,
                                                     _ label: @escaping (T) -> String) -> some View {
        HStack(spacing: 0) {
            ForEach(items) { it in
                Button { sel.wrappedValue = it } label: {
                    Text(label(it)).font(AppFont.sans(14, .medium))
                        .foregroundColor(sel.wrappedValue == it ? .black : .white)
                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                        .background(sel.wrappedValue == it ? th.speed : Color.clear)
                }
            }
        }
        .overlay(Rectangle().stroke(Color.white.opacity(0.2), lineWidth: 1))
        .accessibilityLabel(Text(name))
    }

    private var tripSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            title("QUÃNG ĐƯỜNG")
            actionButton("Reset TRIP / MAX / AVG") { confirmTrip = true }
                .alert(isPresented: $confirmTrip) {
                    Alert(title: Text("Reset chuyến đi?"), message: Text("Trip, Max và Avg speed sẽ về 0."),
                          primaryButton: .destructive(Text("Reset")) { service.resetTrip() },
                          secondaryButton: .cancel(Text("Huỷ")))
                }
            actionButton("Reset ODOMETER") { confirmOdo = true }
        }
    }

    private func actionButton(_ text: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text).font(AppFont.sans(15, .medium)).foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading).padding(12)
                .overlay(Rectangle().stroke(Color.white.opacity(0.2), lineWidth: 1))
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            title("LỊCH SỬ HÀNH TRÌNH (\(store.tracks.count))")
            if store.tracks.isEmpty {
                Text("Chưa có hành trình. Bấm chấm đỏ trên bản đồ ở màn hình chính để bắt đầu ghi.")
                    .font(AppFont.sans(12)).foregroundColor(.gray)
            }
            ForEach(store.tracks) { t in
                HStack(spacing: 6) {
                    Button { detail = t } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(t.title).font(AppFont.sans(15, .medium)).foregroundColor(.white)
                            Text("\(fmt(t.distanceKm, 2)) km · \(fmtDuration(t.duration)) · TB \(fmt(t.avgKmh)) km/h")
                                .font(AppFont.sans(12)).foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Button { if let u = store.gpxURL(for: t) { share = ShareItem(url: u) } } label: {
                        MIcon(d: Icon.share, color: th.speed, size: 22).frame(width: 40, height: 40)
                    }
                    Button { store.delete(t) } label: {
                        MIcon(d: Icon.delete, color: .red, size: 22).frame(width: 40, height: 40)
                    }
                }
                .padding(.leading, 12).padding(.vertical, 4)
                .overlay(Rectangle().stroke(Color.white.opacity(0.2), lineWidth: 1))
            }
        }
        .sheet(item: $detail) { t in
            TrackDetailView(track: t).environmentObject(settings)
        }
    }
}

struct TrackDetailView: View {
    @EnvironmentObject var settings: AppSettings
    @Environment(\.presentationMode) private var pm
    let track: Track

    var body: some View {
        let th = settings.theme
        ZStack(alignment: .top) {
            RouteMapView(coords: track.coords, follow: false, source: settings.mapSource,
                         lineColor: UIColor(th.speed)).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text(track.title).font(AppFont.sans(16, .bold)).foregroundColor(th.speed)
                    Spacer()
                    Button { pm.wrappedValue.dismiss() } label: {
                        MIcon(d: Icon.close, color: .white, size: 24).frame(width: 40, height: 40)
                    }
                }
                HStack {
                    cell("QUÃNG ĐƯỜNG", "\(fmt(track.distanceKm, 2)) KM", th)
                    Spacer()
                    cell("THỜI GIAN", fmtDuration(track.duration), th)
                    Spacer()
                    cell("TB / MAX", "\(fmt(track.avgKmh,0))/\(fmt(track.maxKmh,0))", th)
                }
            }
            .padding(12)
            .background(Color.black.opacity(0.8))
        }
    }

    private func cell(_ a: String, _ b: String, _ th: Theme) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(a).font(AppFont.label(13)).foregroundColor(th.label)
            Text(b).font(AppFont.digital(22)).foregroundColor(th.value)
        }
    }
}
