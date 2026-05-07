//
//  OnboardingView.swift
//  location-notifier
//
//  Created by Max on 2026-05-05.
//

import SwiftUI
import AVKit

private struct RoutePickerView: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        AVRoutePickerView()
    }
    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}

struct OnboardingView: View {
    var onFinish: () -> Void

    private struct Card {
        let icon: String
        let iconColor: Color
        let headline: String
        let body: String
        var showsRoutePicker: Bool = false
    }

    private let cards: [Card] = [
        Card(
            icon: "location.fill.viewfinder",
            iconColor: .blue,
            headline: "Works in the background",
            body: "Location Notifier monitors your location while the app is running in the background. Keep it open for alerts to work — fully closing the app will stop tracking."
        ),
        Card(
            icon: "speaker.wave.3.fill",
            iconColor: .orange,
            headline: "Alarms play even on silent",
            body: "Location Notifier uses background audio, so alarms play through system sound even when your phone is on silent. Adjust your volume and choose an output device below.",
            showsRoutePicker: true
        ),
        Card(
            icon: "lock.shield.fill",
            iconColor: .green,
            headline: "Your location stays private",
            body: "Location data is processed entirely on your device and is never sent to any server."
        ),
        Card(
            icon: "trash.fill",
            iconColor: .red,
            headline: "Swipe to delete",
            body: "Swipe left on any alarm to delete it."
        ),
    ]

    @State private var page = 0

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                ForEach(cards.indices, id: \.self) { i in
                    cardView(cards[i]).tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Button(action: onFinish) {
                Text(page == cards.count - 1 ? "Get Started" : "Next")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
            .animation(.none, value: page)
        }
    }

    private func cardView(_ card: Card) -> some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: card.icon)
                .font(.system(size: 72))
                .foregroundStyle(card.iconColor)
            VStack(spacing: 12) {
                Text(card.headline)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                Text(card.body)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }
            if card.showsRoutePicker {
                RoutePickerView()
                    .frame(width: 44, height: 44)
            }
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }
}
