import SwiftUI
import MapKit

struct RouteMapView: UIViewRepresentable {
    var coords: [CLLocationCoordinate2D]
    var follow: Bool
    var source: MapSource
    var lineColor: UIColor

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> MKMapView {
        let m = MKMapView()
        m.overrideUserInterfaceStyle = .dark
        m.delegate = context.coordinator
        m.showsCompass = false
        m.isRotateEnabled = false
        m.isPitchEnabled = false
        if follow {
            m.showsUserLocation = true
            m.userTrackingMode = .follow
            m.isScrollEnabled = false
        }
        return m
    }

    func updateUIView(_ m: MKMapView, context: Context) {
        let c = context.coordinator
        c.lineColor = lineColor
        guard c.lastSource != source || c.lastCount != coords.count else { return }
        c.lastSource = source
        c.lastCount = coords.count

        m.removeOverlays(m.overlays)
        if source == .google {
            let t = MKTileOverlay(urlTemplate: "https://mt1.google.com/vt/lyrs=m&hl=vi&x={x}&y={y}&z={z}")
            t.canReplaceMapContent = true
            m.addOverlay(t, level: .aboveLabels)
        }
        if coords.count > 1 {
            let line = MKPolyline(coordinates: coords, count: coords.count)
            m.addOverlay(line, level: .aboveLabels)
            if !follow && !c.fitted {
                c.fitted = true
                m.setVisibleMapRect(line.boundingMapRect,
                                    edgePadding: UIEdgeInsets(top: 90, left: 30, bottom: 40, right: 30),
                                    animated: false)
            }
        }
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        var lastSource: MapSource? = nil
        var lastCount = -1
        var fitted = false
        var lineColor: UIColor = .green

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let t = overlay as? MKTileOverlay { return MKTileOverlayRenderer(tileOverlay: t) }
            if let l = overlay as? MKPolyline {
                let r = MKPolylineRenderer(polyline: l)
                r.strokeColor = lineColor
                r.lineWidth = 4
                r.lineJoin = .round
                return r
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}

struct ShareItem: Identifiable { let id = UUID(); let url: URL }

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
