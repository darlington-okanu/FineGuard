import Foundation
import CoreLocation
import MapKit
import Combine
import UserNotifications

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {

    private let manager = CLLocationManager()

    @Published var zoneAlert: String?
    @Published var zoneDistance: String?
    @Published var userLocation: CLLocation?

    var zones: [Zone] = []

    private var lastWarningZone: String?
    private var lastAlertTime: Date = Date(timeIntervalSince1970: 0)

    // ⏱ Cooldown (seconds)
    private let alertCooldown: TimeInterval = 10

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 10
    }

    // MARK: - Permissions

    func requestPermission() {
        manager.requestAlwaysAuthorization()
        manager.startUpdatingLocation()
        requestNotificationPermission()
    }

    func requestNotificationPermission() {

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in

            if let error = error {
                print("Notification permission error:", error)
            }

            print(granted ? "Notifications allowed" : "Notifications denied")
        }
    }

    // MARK: - Notifications

    func sendNotification(title: String, body: String) {

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Geofencing

    func addGeofence(center: CLLocationCoordinate2D, radius: Double, identifier: String) {

        let region = CLCircularRegion(center: center, radius: radius, identifier: identifier)
        region.notifyOnEntry = true
        region.notifyOnExit = false

        manager.startMonitoring(for: region)

        print("Geofence added:", identifier)
    }

    // MARK: - Location Updates

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {

        guard let location = locations.last else { return }
        self.userLocation = location

        // 🧠 Find closest zone
        var closestZone: Zone?
        var smallestDistance: CLLocationDistance = .greatestFiniteMagnitude

        for zone in zones {

            let zoneLocation = CLLocation(
                latitude: zone.center.latitude,
                longitude: zone.center.longitude
            )

            let distance = location.distance(from: zoneLocation)

            if distance < smallestDistance {
                smallestDistance = distance
                closestZone = zone
            }
        }

        guard let zone = closestZone else { return }

        DispatchQueue.main.async {
            self.zoneDistance = "\(Int(smallestDistance)) m from \(zone.name)"
        }

        print("Closest zone:", zone.name, "| Distance:", Int(smallestDistance))

        let now = Date()

        // ✅ EARLY WARNING (SMART + COOLDOWN)
        if smallestDistance < 800 && smallestDistance > zone.radius {

            if lastWarningZone != zone.name &&
               now.timeIntervalSince(lastAlertTime) > alertCooldown {

                lastWarningZone = zone.name
                lastAlertTime = now

                DispatchQueue.main.async {
                    self.zoneAlert = "⚠️ Approaching \(zone.name) (\(Int(smallestDistance))m)"
                    self.sendNotification(
                        title: "Approaching Zone",
                        body: "You are near \(zone.name)"
                    )
                }

                print("Approaching zone:", zone.name)
            }
        }

        // ✅ RESET LOGIC
        if smallestDistance > 1000 {
            lastWarningZone = nil
        }
    }

    // MARK: - Entered Zone

    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {

        let now = Date()

        // ⏱ Prevent spam alerts
        guard now.timeIntervalSince(lastAlertTime) > alertCooldown else { return }

        lastAlertTime = now

        var message = ""

        if region.identifier.contains("ULEZ") {

            message = "🚨 Entered ULEZ Zone.\nPayment required before midnight."

        } else if region.identifier.contains("Congestion") {

            message = "🚨 Congestion Charge Zone.\nPayment required before 22:00 today."

        } else {

            message = "🚨 You entered \(region.identifier)"
        }

        DispatchQueue.main.async {
            self.zoneAlert = message
            self.sendNotification(title: "FineGuard Alert", body: message)
        }

        print("Entered zone:", region.identifier)
    }
}
