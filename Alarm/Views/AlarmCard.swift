//
//  AlarmCard.swift
//  location-notifier
//
//  Created by Max on 2026-02-02.
//

import SwiftUI

struct AlarmCard: View {
    @Bindable var alarm: Alarm
    @State private var isShowingMap = false
    var onShowSettings: () -> Void
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                TextField("Name", text: $alarm.name)
                    .font(.headline)
                Spacer()
                Toggle("", isOn: $alarm.active)
                    .labelsHidden()
            }
            HStack(spacing: 16) {
                Button {
                    isShowingMap = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.and.ellipse")
                        Text(alarm.area.isSet ? "Location set" : "Location")
                    }
                    .font(.subheadline)
                    .foregroundStyle(alarm.area.isSet ? Color.accentColor : Color.secondary)
                }
                .buttonStyle(.plain)
                Button {
                    onShowSettings()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "gear")
                        Text("Settings")
                    }
                    .font(.subheadline)
                    .foregroundStyle(Color.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 12)
        .fullScreenCover(isPresented: $isShowingMap) {
            GeofencePickerView(selectedArea: $alarm.area, alarmName: $alarm.name)
        }
    }
}
