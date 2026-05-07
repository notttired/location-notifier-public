//
//  User.swift
//  location-notifier
//
//  Created by Max on 2026-01-31.
//

import Foundation

enum AlarmSound: String, CaseIterable, Identifiable, Codable {
    case alarm = "Default"
    case blaring_alarm = "Blaring"
    case pulse_alarm = "Pulse"
    case wave_alarm = "Wave"
    var id: String { self.rawValue }

    var fileName: String {
        switch self {
        case .alarm: return "alarm"
        case .blaring_alarm: return "blaring_alarm"
        case .pulse_alarm: return "pulse_alarm"
        case .wave_alarm: return "wave_alarm"
        }
    }
}

struct Settings: Codable {
    var alarmSound: AlarmSound = .alarm

    private static let userDefaultsKey = "AppSettings"

    static func load() -> Settings {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let settings = try? JSONDecoder().decode(Settings.self, from: data) else {
            return Settings()
        }
        return settings
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.userDefaultsKey)
        }
    }
}
