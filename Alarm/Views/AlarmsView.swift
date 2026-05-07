//
//  AlarmsView.swift
//  location-notifier
//
//  Created by Max on 2026-02-02.
//

import SwiftUI
import MapKit

struct AlarmsView: View {
    @Bindable var alarmManager: AlarmManager
    @State private var alarmForSettings: Alarm?

    var body: some View {
        VStack {
            List {
                ForEach(alarmManager.alarms) { alarm in
                    Section {
                        AlarmCard(alarm: alarm, onShowSettings: { alarmForSettings = alarm }, onDelete: { alarmManager.deleteAlarm(id: alarm.id) })
                            .onChange(of: alarm.active) { alarmManager.syncGeofences() }
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    alarmManager.deleteAlarm(id: alarm.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
                Button {
                    alarmManager.addAlarm()
                } label: {
                    Label("New Alarm", systemImage: "plus")
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(8)
            .navigationTitle("Alarms")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationDestination(item: $alarmForSettings) { alarm in
            AlarmSettingsView(settings: Bindable(alarm).settings)
        }
        .environment(alarmManager)
    }
}

#Preview {

}
