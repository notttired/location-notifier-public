//
//  AlarmSettingsView.swift
//  location-notifier
//
//  Created by Max on 2026-02-02.
//

import SwiftUI

struct AlarmSettingsView: View {
    @Binding var settings: AlarmSettings

    var body: some View {
        VStack {
            Form {
                Section(header: Text("Restart after Notification")) {
                    Picker("Mode", selection: $settings.repeatMode) {
                        ForEach(RepeatMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
        }
    }
}
