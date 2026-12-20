//
//  ZoneCircle.swift
//  FineGuard
//
//  Created by Onyekachi Darlington Okanu on 07/03/2026.
//
import MapKit

struct ZoneCircle: Identifiable {
    let id = UUID()
    let center: CLLocationCoordinate2D
    let radius: Double
    let type: ZoneType
}
