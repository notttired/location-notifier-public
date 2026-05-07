//
//  Log.swift
//  location-notifier
//
//  Created by Max on 2026-03-29.
//

import OSLog

enum Log {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "location-notifier"

    static let location = DualLogger(logger: Logger(subsystem: subsystem, category: "location"))
    static let geofence = DualLogger(logger: Logger(subsystem: subsystem, category: "geofence"))
    static let alarm = DualLogger(logger: Logger(subsystem: subsystem, category: "alarm"))
    static let audio = DualLogger(logger: Logger(subsystem: subsystem, category: "audio"))
    static let search = DualLogger(logger: Logger(subsystem: subsystem, category: "search"))
}
