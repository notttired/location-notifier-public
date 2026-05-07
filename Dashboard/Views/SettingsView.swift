//
//  SettingsView.swift
//  location-notifier
//
//  Created by Max on 2026-03-21.
//

import SwiftUI

struct SettingsView: View {
    @Binding var settings: Settings
    var audioManager: AudioManager
    var body: some View {
        Form {
            Section(header: Text("Alarm Sound")) {
                Picker("Sound", selection: $settings.alarmSound) {
                    ForEach(AlarmSound.allCases) { sound in
                        Text(sound.rawValue).tag(sound)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: settings.alarmSound) { _, newSound in
                    audioManager.play_alarm(sound: newSound)
                }
            }
        }
        .navigationTitle("Settings")
    }
}
