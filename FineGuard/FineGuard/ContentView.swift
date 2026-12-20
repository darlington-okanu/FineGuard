import SwiftUI
import MapKit

struct ContentView: View {

    @StateObject private var locationManager = LocationManager()

    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 51.5072, longitude: -0.1276),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )

    @State private var showAlert = false

    // Load zones from CSV
    @State private var zones: [Zone] = []

    var body: some View {

        ZStack {

            // MAP
            Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: zones) { zone in

                MapAnnotation(coordinate: zone.center) {

                    VStack(spacing: 3) {

                        Text(zone.name)
                            .font(.caption2)
                            .padding(5)
                            .background(.ultraThinMaterial)
                            .cornerRadius(6)

                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                            .font(.title2)
                    }
                }
            }
            .ignoresSafeArea()

            VStack {

                Spacer()

                VStack(spacing: 10) {

                    Text("FineGuard")
                        .font(.headline)
                        .fontWeight(.bold)

                    // ALERT TEXT DISPLAY
                    if let alert = locationManager.zoneAlert {

                        Text(alert)
                            .font(.subheadline)
                            .foregroundColor(.red)

                    } else if let distance = locationManager.zoneDistance {

                        Text(distance)
                            .font(.subheadline)
                    }

                    // 🔥 TEST ALERT BUTTON (FOR DEMO & SCREENSHOTS)
                    Button("Trigger Test Alert") {
                        locationManager.zoneAlert = "⚠️ Entering ULEZ Zone"
                    }
                    .font(.caption)
                    .padding(8)
                    .background(Color.red.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(8)

                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .padding()
            }
        }

        // LOAD DATA + SETUP
        .onAppear {

            zones = ZoneLoader.loadZones()

            locationManager.requestPermission()

            locationManager.zones = zones

            zones.forEach { zone in
                locationManager.addGeofence(
                    center: zone.center,
                    radius: zone.radius,
                    identifier: zone.name
                )
            }

            // 🔥 AUTO TEST ALERT (REMOVE AFTER SCREENSHOT)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                locationManager.zoneAlert = "⚠️ Test Alert: Entering Zone"
            }
        }

        // FOLLOW DRIVER LOCATION
        .onReceive(locationManager.$userLocation) { location in
            if let location = location {
                region.center = location.coordinate
            }
        }

        // TRIGGER ALERT POPUP
        .onChange(of: locationManager.zoneAlert) { newValue in
            if newValue != nil {
                showAlert = true
            }
        }

        // ALERT POPUP
        .alert(isPresented: $showAlert) {

            Alert(
                title: Text("FineGuard Alert"),
                message: Text(locationManager.zoneAlert ?? ""),
                dismissButton: .default(Text("OK")) {
                    locationManager.zoneAlert = nil
                }
            )
        }
    }

    // MARK: - Zone colour helper

    func color(for type: ZoneType) -> Color {

        switch type {

        case .ulez:
            return .blue

        case .congestion:
            return .orange

        case .test:
            return .red
        }
    }
}
