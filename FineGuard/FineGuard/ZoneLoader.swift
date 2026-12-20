//
//  ZoneLoader.swift
//  FineGuard
//
//  Created by Onyekachi Darlington Okanu on 06/03/2026.
//
import Foundation
import CoreLocation

class ZoneLoader {

    static func loadZones() -> [Zone] {

        guard let path = Bundle.main.path(forResource: "zones", ofType: "csv") else {
            print("CSV file not found")
            return []
        }

        do {
            let data = try String(contentsOfFile: path)

            var zones: [Zone] = []

            let rows = data.components(separatedBy: "\n")

            for row in rows.dropFirst() {

                let columns = row.components(separatedBy: ",")

                if columns.count < 5 { continue }

                let name = columns[0]

                let typeString = columns[1]

                let latitude = Double(columns[2]) ?? 0
                let longitude = Double(columns[3]) ?? 0
                let radius = Double(columns[4]) ?? 200

                let type: ZoneType

                switch typeString {
                case "ulez":
                    type = .ulez
                case "congestion":
                    type = .congestion
                default:
                    type = .test
                }

                let zone = Zone(
                    name: name,
                    type: type,
                    center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
                    radius: radius
                )

                zones.append(zone)
            }

            return zones

        } catch {
            print("Error loading CSV")
            return []
        }
    }
}
