//
//  location_notifierApp.swift
//  location-notifier
//
//  Created by Max on 2026-01-31.
//

import SwiftUI
import SwiftData
import AVFoundation

@main
struct location_notifierApp: App {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    var body: some Scene {
        WindowGroup {
            DashboardView()
                .fullScreenCover(isPresented: .constant(!hasSeenOnboarding)) {
                    OnboardingView {
                        hasSeenOnboarding = true
                    }
                }
        }
        .modelContainer(for: Alarm.self)
    }
}
