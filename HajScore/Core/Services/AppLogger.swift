import Foundation
import os

enum AppLogger {
    static let general = Logger(subsystem: Bundle.main.bundleIdentifier ?? "HajScore", category: "general")
    static let auth = Logger(subsystem: Bundle.main.bundleIdentifier ?? "HajScore", category: "auth")
    static let iap = Logger(subsystem: Bundle.main.bundleIdentifier ?? "HajScore", category: "iap")
    static let storage = Logger(subsystem: Bundle.main.bundleIdentifier ?? "HajScore", category: "storage")
    static let notifications = Logger(subsystem: Bundle.main.bundleIdentifier ?? "HajScore", category: "notifications")
}

