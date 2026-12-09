import SwiftUI
import CoreLocation

struct ContentView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var service: SpeedService
    @EnvironmentObject var store: TrackStore
    @State private var showSettings = false

    private var th: Theme { settings.theme }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if th.isCyber { CyberBackground().ignoresSafeArea() }

            GeometryReader { geo in
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        Button { showSettings = true } label: {
                            MIcon(d: Icon.settings, color: Color.white.opacity(0.55), size: 26)
                                .frame(width: 48, height: 48)
                        }
                    }
                    Spacer(minLength: 0)
                    speedBlock(geo.size)
                    Spacer(minLength: 0)
                    midRow
                    if settings.showMap { mapBox(height: geo.size.height * 0.22) }
                    else { Spacer().frame(height: 24) }
                    bottomRow
                }
                .padding(.bottom, 8)
            }
        }
        .statusBar(hidden: true)
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(settings).environmentObject(service).environmentObject(store)
        }
    }

    // MARK: Tốc độ trung tâm
    private func speedBlock(_ size: CGSize) -> some View {
        let fs = min(size.width * 0.63, size.height * 0.34)
        return VStack(alignment: .trailing, spacing: -fs * 0.08) {
            Text(fmt(service.speedKmh))
                .font(settings.digitFont.font(fs))
                .foregroundColor(th.speed)
                .lineLimit(1).minimumScaleFactor(0.3)
                .frame(maxWidth: .infinity)
            HStack {
                if service.status == .denied || service.status == .restricted {
                    Text("Hãy bật quyền Vị trí cho app\ntrong Cài đặt iOS")
                        .font(AppFont.sans(11)).foregroundColor(.red)
                } else if let a = service.accuracy {
                    Text("GPS ±\(Int(a)) m").font(AppFont.sans(11)).foregroundColor(th.speed.opacity(0.5))
                } else {
                    Text("Đang tìm GPS…").font(AppFont.sans(11)).foregroundColor(th.speed.opacity(0.5))
                }
                Spacer()
                Text("KM/H").font(settings.digitFont.font(30)).foregroundColor(th.speed)
                    .padding(.trailing, 14)
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: MAX - Giờ - AVG
    private var midRow: some View {
        HStack(alignment: .bottom) {
            stat("MAX SPEED", "\(fmt(service.maxKmh)) KM/H", .leading)
            Spacer()
            stat("AVG SPEED", "\(fmt(service.avgKmh)) KM/H", .trailing)
        }
        .overlay(
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                Text(clock(ctx.date)).font(AppFont.digital(30)).foregroundColor(th.clock)
            }
            .offset(y: 4)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    private func clock(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = settings.use24h ? "HH:mm" : "hh:mm a"
        return f.string(from: d)
    }

    // MARK: Bản đồ + ghi hành trình
    private func mapBox(height: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            RouteMapView(coords: service.recCoords, follow: true,
                         source: settings.mapSource, lineColor: UIColor(th.speed))
            HStack(spacing: 8) {
                Button(action: toggleRecord) {
                    MIcon(d: service.isRecording ? Icon.stop : Icon.record,
                          color: service.isRecording ? .white : .red, size: 22)
                        .frame(width: 34, height: 34)
                        .background(Color.black.opacity(0.7))
                        .overlay(Rectangle().stroke(th.outline, lineWidth: 1))
                }
                if service.isRecording, let s = service.recStart {
                    TimelineView(.periodic(from: .now, by: 1)) { ctx in
                        Text("REC \(fmtDuration(ctx.date.timeIntervalSince(s)))  \(fmt(service.recDistanceKm, 2)) KM")
                            .font(AppFont.digital(18)).foregroundColor(th.speed)
                            .padding(.horizontal, 6).padding(.vertical, 5)
                            .background(Color.black.opacity(0.7))
                    }
                }
            }
            .padding(6)
        }
        .frame(height: height)
        .overlay(Rectangle().stroke(th.outline, lineWidth: 1))
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    private func toggleRecord() {
        if service.isRecording {
            if let t = service.stopRecording() { store.add(t) }
        } else {
            service.startRecording()
        }
    }

    // MARK: ODO - TRIP
    private var bottomRow: some View {
        HStack(alignment: .top) {
            stat("ODOMETER", "\(fmt(service.odoKm)) KM", .leading)
            Spacer()
            stat("TRIP METER", "\(fmt(service.tripKm)) KM", .trailing)
        }
        .padding(.horizontal, 16)
    }

    private func stat(_ title: String, _ value: String, _ align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 2) {
            Text(title).font(AppFont.label(19)).foregroundColor(th.label)
            Text(value).font(AppFont.digital(24)).foregroundColor(th.value)
        }
    }
}
