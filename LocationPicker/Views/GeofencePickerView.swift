//
//  GeofencePickerView.swift
//  location-notifier
//
//  Created by Max on 2026-03-09.
//

import SwiftUI
import MapKit
import OSLog
import SwiftData

struct GeofencePickerView: View {
    @Binding var selectedArea: LocationArea
    @Binding var alarmName: String
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedItem: MKMapItem?
    @State private var searchViewModel = SearchViewModel()
    @Environment(AlarmManager.self) private var alarmManager
    @State private var isDraggingSlider = false
    @State private var sliderPosition: Double = 0
    @State private var showLocationAlert = false

    // Maps slider position (0...1) to radius (100...10000) exponentially:
    // t=0 → 100m, t=0.5 → 1km, t=1 → 10km
    private var exponentialRadiusBinding: Binding<Double> {
        Binding(
            get: { isDraggingSlider ? sliderPosition : log10(selectedArea.radius / 100) / 2 },
            set: { sliderPosition = $0 }
        )
    }

    private var displayRadius: Double {
        isDraggingSlider ? 100 * pow(10, 2 * sliderPosition) : selectedArea.radius
    }

    private var radiusText: String {
        let r = displayRadius
        if r >= 1000 {
            return String(format: "%.1f km", r / 1000)
        } else {
            return "\(Int(round(r))) m"
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                MapReader { proxy in
                    Map(position: $position, selection: $selectedItem) {
                        UserAnnotation()
                        if let location = selectedArea.center {
                            Marker("Target", coordinate: location)
                            MapCircle(center: location, radius: displayRadius)
                                .foregroundStyle(.blue.opacity(0.3))
                                .stroke(.blue, lineWidth: 2)
                        }
                        ForEach(searchViewModel.searchResults) { result in
                            Marker(item: result.item)
                        }
                    }
                    .onTapGesture { screenPoint in
                        let coordinate = proxy.convert(screenPoint, from: .local)
                        if let coord = coordinate {
                            selectedArea.center = coord
                        }
                    }
                    .safeAreaInset(edge: .top) {
                        SearchView(searchViewModel: searchViewModel)
                    }
                }
                .onChange(of: searchViewModel.fullSearchText) { _, newText in
                    if newText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return }

                    let span = MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                    let region: MKCoordinateRegion?
                    if let areaCenter = self.selectedArea.center {
                        region = MKCoordinateRegion(center: areaCenter, span: span)
                    } else if let lastLocation = alarmManager.locationManager.lastLocation {
                        region = MKCoordinateRegion(center: lastLocation.coordinate, span: span)
                    } else {
                        region = nil
                    }

                    searchViewModel.performFullSearch(region: region) { results in
                        if let coord = results.first?.item.placemark.coordinate {
                            Log.search.info("GeofencePicker zooming to (\(coord.latitude), \(coord.longitude))")
                            position = .camera(MapCamera(centerCoordinate: coord, distance: 5000))
                        } else {
                            Log.search.debug("GeofencePicker: no search results to zoom to")
                        }
                    }
                }
                .onChange(of: selectedItem) { _, newItem in
                    if let coordinate = newItem?.placemark.coordinate {
                        selectedArea.center = coordinate
                    }
                }
            }
            .toolbar {
                if selectedArea.isSet {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Clear", role: .destructive) {
                            selectedArea.center = nil
                        }
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if !searchViewModel.fullSearchText.isEmpty && alarmName == "New Alarm" {
                            alarmName = searchViewModel.fullSearchText
                        }
                        alarmManager.syncGeofences()
                        dismiss()
                    }
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .onAppear {
                alarmManager.locationManager.ensureAuthorization { status in
                    showLocationAlert = status == .denied || status == .restricted
                }
            }
            .alert("Location Access Required", isPresented: $showLocationAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Location Notifier needs location access while in use to trigger alarms. Please enable it in Settings.")
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 12) {
                    HStack {
                        Label("Radius", systemImage: "circle.dashed")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(radiusText)
                            .font(.subheadline.weight(.semibold))
                            .monospacedDigit()
                    }

                    Slider(
                        value: exponentialRadiusBinding,
                        in: 0...1
                    ) {
                        Text("Radius")
                    } minimumValueLabel: {
                        Text("100 m")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    } maximumValueLabel: {
                        Text("10 km")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    } onEditingChanged: { editing in
                        isDraggingSlider = editing
                        if !editing {
                            selectedArea.radius = 100 * pow(10, 2 * sliderPosition)
                        }
                    }
                    .tint(.blue)
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal)
            }
        }
    }
}

#Preview {
    @Previewable @State var area = LocationArea(
        center: CLLocationCoordinate2D(latitude: 37.3318, longitude: -122.0312),
        radius: 300
    )
    @Previewable @State var name = "Home"

    let container = try! ModelContainer(for: Alarm.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let alarmManager = AlarmManager(modelContext: container.mainContext)

    GeofencePickerView(selectedArea: $area, alarmName: $name)
        .environment(alarmManager)
        .preferredColorScheme(.dark)
}
