//
//  DashboardView.swift
//  location-notifier
//
//  Created by Max on 2026-03-21.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var alarmManager: AlarmManager?
    @State private var colorScheme: ColorScheme = .light

    var body: some View {
        Group {
            if let alarmManager {
                NavigationStack {
                    VStack {
                        AlarmsView(alarmManager: alarmManager)
                    }
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            HStack {
                                Button {
                                    colorScheme = colorScheme == .light ? .dark : .light
                                } label: {
                                    Image(systemName: colorScheme == .light ? "moon.fill" : "sun.max.fill")
                                }
                                NavigationLink {
                                    SettingsView(
                                        settings: Binding(
                                            get: { alarmManager.settings },
                                            set: { alarmManager.settings = $0 }
                                        ),
                                        audioManager: alarmManager.audioManager
                                    )
                                } label: {
                                    Image(systemName: "gear")
                                }
                            }
                        }
                    }
                    .preferredColorScheme(colorScheme)
                }
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if alarmManager == nil {
                alarmManager = AlarmManager(modelContext: modelContext)
            }
        }
    }
}

#Preview {
    let container: ModelContainer = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let c = try! ModelContainer(for: Alarm.self, configurations: config)
        [
            Alarm(name: "Home", active: true, repeatMode: .always,
                  centerLatitude: 37.3318, centerLongitude: -122.0312, radius: 200),
            Alarm(name: "Work", active: true, repeatMode: .never,
                  centerLatitude: 37.7749, centerLongitude: -122.4194, radius: 500),
            Alarm(name: "Grocery Store", active: false, repeatMode: .always),
        ].forEach { c.mainContext.insert($0) }
        return c
    }()
    DashboardView()
        .modelContainer(container)
        .preferredColorScheme(.dark)
}
