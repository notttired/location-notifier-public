//
//  Alarm.swift
//  location-notifier
//
//  Created by Max on 2026-02-09.
//

import SwiftUI
import SwiftData
import CoreLocation

@Model
class Alarm {
    var id: UUID = UUID()
    var name: String = "New Alarm"
    var active: Bool = true
    var repeatModeRaw: String = RepeatMode.always.rawValue
    var centerLatitude: Double?
    var centerLongitude: Double?
    var radius: Double = 100

    init(id: UUID = UUID(), name: String = "New Alarm", active: Bool = true, repeatMode: RepeatMode = .always, centerLatitude: Double? = nil, centerLongitude: Double? = nil, radius: Double = 100) {
        self.id = id
        self.name = name
        self.active = active
        self.repeatModeRaw = repeatMode.rawValue
        self.centerLatitude = centerLatitude
        self.centerLongitude = centerLongitude
        self.radius = radius
    }

    var area: LocationArea {
        get {
            var loc = LocationArea()
            if let lat = centerLatitude, let lon = centerLongitude {
                loc.center = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            }
            loc.radius = radius
            return loc
        }
        set {
            centerLatitude = newValue.center?.latitude
            centerLongitude = newValue.center?.longitude
            radius = newValue.radius
        }
    }

    var repeatMode: RepeatMode {
        get { RepeatMode(rawValue: repeatModeRaw) ?? .always }
        set { repeatModeRaw = newValue.rawValue }
    }

    var settings: AlarmSettings {
        get {
            AlarmSettings(active: active, repeatMode: repeatMode)
        }
        set {
            active = newValue.active
            repeatMode = newValue.repeatMode
        }
    }
}

enum RepeatMode: String, CaseIterable, Identifiable, Codable {
    case never = "Never"
    case always = "Always"
    var id: String { self.rawValue }
}

struct AlarmSettings: Equatable, Hashable {
    var active = true
    var repeatMode: RepeatMode = .always
}
