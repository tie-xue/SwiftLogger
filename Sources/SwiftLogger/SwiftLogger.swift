//
//  SwiftLogger.swift
//  SwiftLogger
//
//  A lightweight, production-safe logging framework for iOS/macOS.
//  Features automatic debugger detection, async output, and compile-time safety.
//

import Foundation

// MARK: - LogLevel

/// Log level enumeration
public enum LogLevel: Int, CaseIterable, Comparable {
    case verbose = 0
    case debug = 1
    case info = 2
    case warning = 3
    case error = 4
    case none = 5

    public var emoji: String {
        switch self {
        case .verbose: return "💬"
        case .debug: return "🐛"
        case .info: return "ℹ️"
        case .warning: return "⚠️"
        case .error: return "❌"
        case .none: return ""
        }
    }

    public var name: String {
        switch self {
        case .verbose: return "VERBOSE"
        case .debug: return "DEBUG"
        case .info: return "INFO"
        case .warning: return "WARNING"
        case .error: return "ERROR"
        case .none: return "NONE"
        }
    }

    public static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }
}

// MARK: - LogDestination

/// Protocol for custom log destinations
public protocol LogDestination {
    func log(level: LogLevel, message: String, file: String, line: Int, function: String, timestamp: Date)
}

/// Console log destination (default)
public struct ConsoleDestination: LogDestination {
    public init() {}

    public func log(level: LogLevel, message: String, file: String, line: Int, function: String, timestamp: Date) {
        // Default implementation does nothing - actual printing is handled by Logger
    }
}

// MARK: - LoggerConfiguration

/// Logger configuration
public struct LoggerConfiguration {
    /// Whether logging is enabled
    public var isEnabled: Bool

    /// Minimum log level to display
    public var minLevel: LogLevel

    /// Whether to show timestamps
    public var showTimestamp: Bool

    /// Whether to show thread info
    public var showThread: Bool

    /// Whether to show file/line info
    public var showLocation: Bool

    /// Whether to show emojis
    public var showEmoji: Bool

    /// Custom date format (default: "HH:mm:ss.SSS")
    public var dateFormat: String

    /// Custom destinations for log forwarding
    public var destinations: [LogDestination]

    /// Default configuration
    public static let `default` = LoggerConfiguration(
        isEnabled: true,
        minLevel: .debug,
        showTimestamp: true,
        showThread: true,
        showLocation: true,
        showEmoji: true,
        dateFormat: "HH:mm:ss.SSS",
        destinations: []
    )

    /// Production configuration (warnings and errors only, minimal output)
    public static let production = LoggerConfiguration(
        isEnabled: true,
        minLevel: .warning,
        showTimestamp: false,
        showThread: false,
        showLocation: true,
        showEmoji: true,
        dateFormat: "HH:mm:ss",
        destinations: []
    )

    /// Development configuration (all logs, full detail)
    public static let development = LoggerConfiguration(
        isEnabled: true,
        minLevel: .verbose,
        showTimestamp: true,
        showThread: true,
        showLocation: true,
        showEmoji: true,
        dateFormat: "HH:mm:ss.SSS",
        destinations: []
    )

    public init(
        isEnabled: Bool = true,
        minLevel: LogLevel = .debug,
        showTimestamp: Bool = true,
        showThread: Bool = true,
        showLocation: Bool = true,
        showEmoji: Bool = true,
        dateFormat: String = "HH:mm:ss.SSS",
        destinations: [LogDestination] = []
    ) {
        self.isEnabled = isEnabled
        self.minLevel = minLevel
        self.showTimestamp = showTimestamp
        self.showThread = showThread
        self.showLocation = showLocation
        self.showEmoji = showEmoji
        self.dateFormat = dateFormat
        self.destinations = destinations
    }
}

// MARK: - Logger

/// Main logger class
public enum Logger {

    // MARK: - Configuration

    /// Current configuration
    public static var configuration = LoggerConfiguration.default

    /// Convenience: enable/disable logging
    public static var isEnabled: Bool {
        get { configuration.isEnabled }
        set { configuration.isEnabled = newValue }
    }

    /// Convenience: minimum log level
    public static var minLevel: LogLevel {
        get { configuration.minLevel }
        set { configuration.minLevel = newValue }
    }

    // MARK: - Environment Detection

    /// Whether debugger is attached (cached at launch)
    public static let isDebuggerAttached: Bool = {
        var info = kinfo_proc()
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        var size = MemoryLayout<kinfo_proc>.stride
        let result = sysctl(&mib, UInt32(mib.count), &info, &size, nil, 0)
        return result == 0 && (info.kp_proc.p_flag & P_TRACED) != 0
    }()

    /// Whether running in simulator
    public static let isSimulator: Bool = {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }()

    // MARK: - Async Queue

    /// Serial queue for async log output (prevents blocking main thread when debugger attached)
    private static let logQueue = DispatchQueue(label: "com.swiftlogger.queue", qos: .utility)

    // MARK: - Date Formatter

    private static var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter
    }()

    // MARK: - Core Logging Methods

    /// Log verbose message
    public static func verbose(
        _ message: @autoclosure () -> String,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: .verbose, message: message(), file: file, line: line, function: function)
    }

    /// Log debug message
    public static func debug(
        _ message: @autoclosure () -> String,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: .debug, message: message(), file: file, line: line, function: function)
    }

    /// Log info message
    public static func info(
        _ message: @autoclosure () -> String,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: .info, message: message(), file: file, line: line, function: function)
    }

    /// Log warning message
    public static func warning(
        _ message: @autoclosure () -> String,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: .warning, message: message(), file: file, line: line, function: function)
    }

    /// Log error message
    public static func error(
        _ message: @autoclosure () -> String,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: .error, message: message(), file: file, line: line, function: function)
    }

    // MARK: - Core Implementation

    private static func log(
        level: LogLevel,
        message: String,
        file: String,
        line: Int,
        function: String
    ) {
        guard configuration.isEnabled else { return }
        guard level >= configuration.minLevel else { return }

        let timestamp = Date()
        let formattedMessage = formatMessage(
            level: level,
            message: message,
            file: file,
            line: line,
            function: function,
            timestamp: timestamp
        )

        // Smart output: async when debugger attached, sync otherwise
        if isDebuggerAttached {
            logQueue.async {
                Swift.print(formattedMessage)
            }
        } else {
            Swift.print(formattedMessage)
        }

        // Forward to custom destinations
        for destination in configuration.destinations {
            destination.log(level: level, message: message, file: file, line: line, function: function, timestamp: timestamp)
        }
    }

    private static func formatMessage(
        level: LogLevel,
        message: String,
        file: String,
        line: Int,
        function: String,
        timestamp: Date
    ) -> String {
        var parts: [String] = []

        // Timestamp
        if configuration.showTimestamp {
            if dateFormatter.dateFormat != configuration.dateFormat {
                dateFormatter.dateFormat = configuration.dateFormat
            }
            parts.append("[\(dateFormatter.string(from: timestamp))]")
        }

        // Thread
        if configuration.showThread {
            if Thread.isMainThread {
                parts.append("[Main]")
            } else {
                parts.append("[T:\(Thread.current.hash)]")
            }
        }

        // Level
        if configuration.showEmoji {
            parts.append("\(level.emoji) [\(level.name)]")
        } else {
            parts.append("[\(level.name)]")
        }

        // Location
        if configuration.showLocation {
            let filename = (file as NSString).lastPathComponent
            parts.append("[\(filename):\(line)]")
            parts.append(function)
        }

        parts.append("->")
        parts.append(message)

        return parts.joined(separator: " ")
    }
}

// MARK: - Extended Features

extension Logger {

    /// Dump object details
    public static func dump<T>(
        _ object: T,
        name: String? = nil,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        guard configuration.isEnabled else { return }
        guard LogLevel.debug >= configuration.minLevel else { return }

        let filename = (file as NSString).lastPathComponent
        let objectName = name ?? "Object"

        var parts: [String] = []
        if configuration.showTimestamp {
            parts.append("[\(dateFormatter.string(from: Date()))]")
        }
        if configuration.showThread {
            parts.append(Thread.isMainThread ? "[Main]" : "[T:\(Thread.current.hash)]")
        }
        parts.append("🔍 [DUMP]")
        if configuration.showLocation {
            parts.append("[\(filename):\(line)] \(function)")
        }
        parts.append("-> \(objectName):")

        let header = parts.joined(separator: " ")

        if isDebuggerAttached {
            logQueue.async {
                Swift.print(header)
                Swift.dump(object)
            }
        } else {
            Swift.print(header)
            Swift.dump(object)
        }
    }

    /// Measure execution time
    @discardableResult
    public static func measure<T>(
        name: String = "Operation",
        file: String = #file,
        line: Int = #line,
        function: String = #function,
        operation: () throws -> T
    ) rethrows -> T {
        guard configuration.isEnabled, LogLevel.debug >= configuration.minLevel else {
            return try operation()
        }

        let startTime = CFAbsoluteTimeGetCurrent()
        let result = try operation()
        let elapsed = CFAbsoluteTimeGetCurrent() - startTime

        let filename = (file as NSString).lastPathComponent
        var parts: [String] = []
        if configuration.showTimestamp {
            parts.append("[\(dateFormatter.string(from: Date()))]")
        }
        if configuration.showThread {
            parts.append(Thread.isMainThread ? "[Main]" : "[T:\(Thread.current.hash)]")
        }
        parts.append("⏱️ [MEASURE]")
        if configuration.showLocation {
            parts.append("[\(filename):\(line)] \(function)")
        }
        parts.append("-> \(name): \(String(format: "%.4f", elapsed))s")

        let message = parts.joined(separator: " ")

        if isDebuggerAttached {
            logQueue.async {
                Swift.print(message)
            }
        } else {
            Swift.print(message)
        }

        return result
    }

    /// Conditional logging
    public static func `if`(
        _ condition: @autoclosure () -> Bool,
        level: LogLevel = .debug,
        _ message: @autoclosure () -> String,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        guard condition() else { return }
        log(level: level, message: message(), file: file, line: line, function: function)
    }

    /// Log with custom level
    public static func custom(
        level: LogLevel,
        _ message: @autoclosure () -> String,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: level, message: message(), file: file, line: line, function: function)
    }
}

// MARK: - Configuration Presets

extension Logger {

    /// Apply development configuration
    public static func useDevelopmentMode() {
        configuration = .development
    }

    /// Apply production configuration
    public static func useProductionMode() {
        configuration = .production
    }

    /// Disable all logging
    public static func disable() {
        configuration.isEnabled = false
    }

    /// Enable all logging at verbose level
    public static func enableAll() {
        configuration.isEnabled = true
        configuration.minLevel = .verbose
    }
}

// MARK: - Global Convenience

/// Quick access to Logger
public let Log = Logger.self
