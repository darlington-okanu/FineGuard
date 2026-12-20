import Foundation
import CoreLocation

enum ZoneType {
    case ulez
    case congestion
    case test
}

struct Zone: Identifiable {

    let id = UUID()
    let name: String
    let type: ZoneType
    let center: CLLocationCoordinate2D
    let radius: Double
}
