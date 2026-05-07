//
//  DualLogger.swift
//  location-notifier
//

import OSLog

struct DualLogger {
    let logger: Logger

    func debug(_ message: String) { logger.debug("\(message)") }
    func info(_ message: String) { logger.info("\(message)") }
    func notice(_ message: String) { logger.notice("\(message)") }
    func warning(_ message: String) { logger.warning("\(message)") }
    func error(_ message: String) { logger.error("\(message)") }
}
