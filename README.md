# SwiftLogger

[English](README.md) | [中文](README_CN.md)

A lightweight, production-safe logging framework for iOS/macOS.

## Features

- **Smart Async Output**: Automatically uses async logging when debugger is attached to prevent blocking
- **5 Log Levels**: verbose, debug, info, warning, error
- **Configurable Output**: timestamps, thread info, file/line location, emojis
- **Performance Measurement**: Built-in `measure` function for timing code blocks
- **Custom Destinations**: Forward logs to custom handlers (file, network, analytics)
- **Zero Dependencies**: Pure Foundation implementation
- **Cross-Platform**: iOS, macOS, tvOS, watchOS

## Requirements

- iOS 12.0+ / macOS 10.14+ / tvOS 12.0+ / watchOS 5.0+
- Swift 5.0+

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/tie-xue/SwiftLogger.git", from: "1.0.0")
]
```

### CocoaPods

```ruby
pod 'SwiftLogger', '~> 1.0'
```

## Usage

### Basic Logging

```swift
import SwiftLogger

// Using the Logger enum directly
Logger.verbose("Detailed trace info")
Logger.debug("Debug information")
Logger.info("General information")
Logger.warning("Warning message")
Logger.error("Error occurred")

// Or use the global convenience alias
Log.debug("This works too!")
```

### Output Example

```
[14:32:15.123] [Main] 🐛 [DEBUG] [MyFile.swift:42] myFunction() -> Debug message
[14:32:15.125] [T:12345] ⚠️ [WARNING] [MyFile.swift:45] myFunction() -> Warning!
```

### Configuration

```swift
// Use preset configurations
Logger.useDevelopmentMode()  // All logs, full detail
Logger.useProductionMode()   // Warnings and errors only

// Or customize
Logger.configuration = LoggerConfiguration(
    isEnabled: true,
    minLevel: .info,
    showTimestamp: true,
    showThread: false,
    showLocation: true,
    showEmoji: true,
    dateFormat: "HH:mm:ss"
)

// Quick toggles
Logger.isEnabled = false  // Disable all logging
Logger.minLevel = .warning  // Only warnings and errors
```

### Performance Measurement

```swift
// Measure execution time
let result = Logger.measure(name: "Database Query") {
    database.fetchAllRecords()
}
// Output: ⏱️ [MEASURE] [File.swift:10] func() -> Database Query: 0.0234s
```

### Object Dumping

```swift
let user = User(name: "John", age: 30)
Logger.dump(user, name: "Current User")
// Output: 🔍 [DUMP] [File.swift:15] func() -> Current User:
// ▿ User
//   - name: "John"
//   - age: 30
```

### Conditional Logging

```swift
Logger.if(debugMode, level: .debug, "Debug mode is enabled")
```

### Custom Destinations

Forward logs to custom handlers:

```swift
struct FileDestination: LogDestination {
    let fileURL: URL

    func log(level: LogLevel, message: String, file: String, line: Int, function: String, timestamp: Date) {
        let entry = "[\(timestamp)] [\(level.name)] \(message)\n"
        // Write to file...
    }
}

Logger.configuration.destinations.append(FileDestination(fileURL: logFileURL))
```

## Log Levels

| Level | Use Case | Emoji |
|-------|----------|-------|
| `.verbose` | Detailed tracing | 💬 |
| `.debug` | Development debugging | 🐛 |
| `.info` | General information | ℹ️ |
| `.warning` | Potential issues | ⚠️ |
| `.error` | Errors and failures | ❌ |
| `.none` | Disable all logging | - |

## Performance Tips

1. **Autoclosure**: Message parameters use `@autoclosure` - expensive string operations are only evaluated if the log will actually be printed.

2. **Async on Debugger**: When Xcode debugger is attached, logs are written asynchronously to prevent blocking the main thread.

3. **Level Filtering**: Set appropriate `minLevel` in production to skip unnecessary log processing.

```swift
// This expensive operation only runs if debug level is enabled
Logger.debug("User data: \(expensiveJSONSerialization(user))")
```

## License

MIT License - see [LICENSE](LICENSE) for details.
