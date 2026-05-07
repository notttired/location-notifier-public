//
//  AlarmManager.swift
//  location-notifier
//
//  Created by Max on 2026-03-09.
//

import SwiftUI
import SwiftData
import MapKit
import OSLog

@Observable
class AlarmManager {
    var alarms: [Alarm] = [] {
        didSet {
            syncGeofences()
        }
    }

    var settings: Settings {
        didSet {
            settings.save()
        }
    }

    let locationManager: AbsoluteLocationManager
    let audioManager: AudioManager
    private var regionListenerTask: Task<Void, Never>?
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.settings = Settings.load()
        self.locationManager = AbsoluteLocationManager()
        self.audioManager = AudioManager()

        let descriptor = FetchDescriptor<Alarm>()
        self.alarms = (try? modelContext.fetch(descriptor)) ?? []
        Log.alarm.info("AlarmManager initialized with \(self.alarms.count) alarms")

        startListening()
    }

    func addAlarm() {
        let alarm = Alarm()
        modelContext.insert(alarm)
        alarms.append(alarm)
        Log.alarm.info("Added new alarm: \(alarm.id) (\"\(alarm.name)\")")
    }

    func deleteAlarm(id: UUID) {
        let name = alarms.first(where: { $0.id == id })?.name ?? "unknown"
        if let alarm = alarms.first(where: { $0.id == id }) {
            modelContext.delete(alarm)
        }
        alarms.removeAll { $0.id == id }
        Log.alarm.info("Deleted alarm: \(id) (\"\(name)\")")
    }

    func syncGeofences() {
        let newGeofences = alarms.filter { $0.active && $0.area.isSet }.map { $0.area }
        Log.alarm.info("Syncing geofences: \(newGeofences.count) active / \(alarms.count) total alarms")
        locationManager.syncGeofences(newGeofences: Set(newGeofences))
    }

    private func startListening() {
        regionListenerTask?.cancel()
        Log.alarm.info("Starting region event listener")
        regionListenerTask = Task { [weak self] in
            guard let self else { return }
            for await region in self.locationManager.regionEvents {
                Log.alarm.notice("Region event triggered for: \(region.identifier), playing alarm")
                self.audioManager.play_alarm(sound: self.settings.alarmSound)

                if let area = self.locationManager.id_to_area(id: region.identifier),
                   let alarm = self.alarms.first(where: { $0.area == area }),
                   alarm.repeatMode == .never {
                    await MainActor.run {
                        alarm.active = false
                        self.syncGeofences()
                    }
                    Log.alarm.info("Alarm \(alarm.id) set to inactive after one-shot notification")
                }
            }
        }
    }
}
