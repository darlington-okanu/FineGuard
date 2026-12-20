# FineGuard

A location-based traffic-compliance iOS app, built as my final-year project for my BSc Software Engineering degree at the University of Hertfordshire (graded 70%).

FineGuard runs in the background while you drive and warns you as you approach a traffic enforcement zone, so you can check your speed and driving in good time rather than after a fine arrives.

## What it does

- **Live location tracking** with CoreLocation (best-accuracy, with a distance filter to save battery).
- **Enforcement zones** loaded from a bundled data file (`zones.csv`) and drawn on the map as circles using MapKit.
- **Proximity alerts** — when you enter range of a zone, the app shows your distance to it and sends a local notification (UserNotifications), with a cooldown so you are not spammed by repeat alerts for the same zone.
- **Simple on-device registration** — a lightweight user profile stored locally on the phone; no account server, no data leaves the device.

## Built with

- Swift and SwiftUI
- CoreLocation — location tracking and permissions
- MapKit — zone display on the map
- UserNotifications — zone alerts

## Project structure

```
FineGuard/
  FineGuard/
    FineGuardApp.swift      app entry point; registration gate
    ContentView.swift       main map view
    LocationManager.swift   location tracking, zone proximity and alerts
    Zone.swift / ZoneLoader.swift / ZoneCircle.swift   zone model, CSV loading, map overlay
    User.swift / UserManager.swift / RegistrationView.swift   local user profile
    zones.csv               enforcement zone data
  FineGuard.xcodeproj
```

## Status

University final-year project (2025–26). Built and tested on iPhone with Xcode.
