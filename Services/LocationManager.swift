//
//  LocationManager.swift
//  location-notifier
//
//  Created by Max on 2026-02-02.
//

import SwiftUI
import MapKit
import OSLog

@Observable
class AbsoluteLocationManager: NSObject, CLLocationManagerDelegate {
    let locationManager = CLLocationManager()
    private var backgroundSession: CLBackgroundActivitySession?
    private var isTracking = false
    private var notifiedGeofences: Set<String> = []
    var lastLocation: CLLocation?
    private var activeGeofences: [LocationArea: String] = [:]

    @ObservationIgnored private var authorizationCompletion: ((CLAuthorizationStatus) -> Void)?
    @ObservationIgnored private var regionContinuation: AsyncStream<CLRegion>.Continuation?
    @ObservationIgnored private(set) lazy var regionEvents: AsyncStream<CLRegion> = {
        AsyncStream { continuation in
            self.regionContinuation = continuation
        }
    }()

    override init() {
        super.init()
        self.locationManager.delegate = self
        self.locationManager.desiredAccuracy = kCLLocationAccuracyBest
        self.locationManager.allowsBackgroundLocationUpdates = true
        self.locationManager.pausesLocationUpdatesAutomatically = false
        self.locationManager.showsBackgroundLocationIndicator = true
        self.locationManager.activityType = .otherNavigation
        self.locationManager.distanceFilter = kCLDistanceFilterNone
        Log.location.info("AbsoluteLocationManager initialized with continuous navigation mode")
        NotificationCenter.default.addObserver(
            self, selector: #selector(appWillTerminate),
            name: UIApplication.willTerminateNotification, object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func appWillTerminate() {
        Log.location.info("App terminating — stopping location tracking")
        stopTracking()
    }

    func ensureAuthorization(completion: ((CLAuthorizationStatus) -> Void)? = nil) {
        let current = locationManager.authorizationStatus
        if current == .notDetermined {
            Log.location.info("Requesting When-In-Use authorization")
            authorizationCompletion = completion
            locationManager.requestWhenInUseAuthorization()
        } else {
            completion?(current)
        }
    }

    private func startTracking() {
        guard !isTracking else {
            Log.location.debug("AbsoluteLocationManager already tracking, skipping start")
            return
        }

        let status = locationManager.authorizationStatus
        guard status == .authorizedWhenInUse || status == .authorizedAlways else {
            Log.location.info("startTracking deferred — auth status \(status.rawValue)")
            return
        }

        Log.location.info("AbsoluteLocationManager starting continuous tracking")
        isTracking = true
        backgroundSession = CLBackgroundActivitySession()
        locationManager.startUpdatingLocation()
    }

    private func restartTracking() {
        Log.location.info("AbsoluteLocationManager restarting tracking (\(self.activeGeofences.count) geofences)")
        stopTracking()
        startTracking()
    }

    func stopTracking() {
        Log.location.info("AbsoluteLocationManager stopping tracking")
        isTracking = false
        locationManager.stopUpdatingLocation()
        backgroundSession?.invalidate()
        backgroundSession = nil
        notifiedGeofences.removeAll()
        Log.location.info("Invalidated background session")
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let currentLocation = locations.last else { return }
        self.lastLocation = currentLocation
        Log.location.debug("Absolute location update: (\(currentLocation.coordinate.latitude), \(currentLocation.coordinate.longitude)) ±\(currentLocation.horizontalAccuracy)m")

        var currentlyInside: Set<String> = []

        for (area, id) in self.activeGeofences {
            guard let center = area.center else { continue }

            let geofenceCenter = CLLocation(latitude: center.latitude, longitude: center.longitude)
            let distance = currentLocation.distance(from: geofenceCenter)

            if distance <= area.radius {
                currentlyInside.insert(id)
                if !self.notifiedGeofences.contains(id) {
                    self.notifiedGeofences.insert(id)
                    let region = CLCircularRegion(center: center, radius: area.radius, identifier: id)
                    Log.geofence.notice("Absolute mode: entered geofence \(id) (distance=\(String(format: "%.1f", distance))m, radius=\(area.radius)m)")
                    self.regionContinuation?.yield(region)
                }
            }
        }

        self.notifiedGeofences = self.notifiedGeofences.intersection(currentlyInside)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Log.location.error("AbsoluteLocationManager error: \(error.localizedDescription)")
    }

    func addGeofence(id: String, area: LocationArea) {
        guard let center = area.center else {
            Log.geofence.warning("Cannot add absolute geofence \(id): center is nil")
            return
        }
        activeGeofences[area] = id
        Log.geofence.info("Added absolute geofence \(id) at (\(center.latitude), \(center.longitude)), radius=\(area.radius)m")

        if let currentLocation = lastLocation {
            let geofenceCenter = CLLocation(latitude: center.latitude, longitude: center.longitude)
            let distance = currentLocation.distance(from: geofenceCenter)
            if distance <= area.radius && !notifiedGeofences.contains(id) {
                notifiedGeofences.insert(id)
                let region = CLCircularRegion(center: center, radius: area.radius, identifier: id)
                Log.geofence.notice("Absolute mode: already inside geofence \(id) on add (distance=\(String(format: "%.1f", distance))m)")
                regionContinuation?.yield(region)
            }
        }
    }

    func removeGeofence(id: String) {
        for (area, areaId) in activeGeofences {
            if areaId == id {
                activeGeofences.removeValue(forKey: area)
                notifiedGeofences.remove(id)
                Log.geofence.info("Removed absolute geofence: \(id)")
                break
            }
        }
    }

    func syncGeofences(newGeofences : Set<LocationArea>) {
        let oldGeofences = Set(self.activeGeofences.keys)
        let toAdd = newGeofences.subtracting(oldGeofences)
        let toRemove = oldGeofences.subtracting(newGeofences)
        Log.geofence.info("Absolute sync: \(toAdd.count) to add, \(toRemove.count) to remove")

        for geofence in toRemove {
            guard let id = self.activeGeofences[geofence] else { continue }
            _ = self.activeGeofences.removeValue(forKey: geofence)
            removeGeofence(id: id)
        }

        for geofence in toAdd {
            guard let id = UUID().uuidString as String? else { continue }
            self.activeGeofences[geofence] = id
            addGeofence(id: id, area: geofence)
        }

        if activeGeofences.isEmpty {
            Log.geofence.info("Absolute sync: no active geofences, stopping tracking")
            stopTracking()
        } else {
            ensureAuthorization()
            restartTracking()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        authorizationCompletion?(status)
        authorizationCompletion = nil
        let statusDescription: String
        switch status {
        case .notDetermined: statusDescription = "notDetermined"
        case .denied: statusDescription = "denied"
        case .restricted: statusDescription = "restricted"
        case .authorizedWhenInUse: statusDescription = "authorizedWhenInUse"
        case .authorizedAlways: statusDescription = "authorizedAlways"
        @unknown default: statusDescription = "unknown(\(status.rawValue))"
        }
        Log.location.info("Authorization changed: \(statusDescription)")
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            if !activeGeofences.isEmpty && !isTracking {
                startTracking()
            }
        case .denied, .restricted:
            stopTracking()
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }

    func id_to_area(id: String) -> LocationArea? {
        for (area, locationId) in self.activeGeofences {
            if id == locationId {
                return area
            }
        }
        return nil
    }
}
