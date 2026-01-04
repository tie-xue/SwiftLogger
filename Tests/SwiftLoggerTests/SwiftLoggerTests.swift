import XCTest
@testable import SwiftLogger

final class SwiftLoggerTests: XCTestCase {

    override func setUp() {
        super.setUp()
        Logger.configuration = .default
    }

    func testLogLevelComparison() {
        XCTAssertTrue(LogLevel.verbose < LogLevel.debug)
        XCTAssertTrue(LogLevel.debug < LogLevel.info)
        XCTAssertTrue(LogLevel.info < LogLevel.warning)
        XCTAssertTrue(LogLevel.warning < LogLevel.error)
        XCTAssertTrue(LogLevel.error < LogLevel.none)
    }

    func testLogLevelEmoji() {
        XCTAssertEqual(LogLevel.verbose.emoji, "💬")
        XCTAssertEqual(LogLevel.debug.emoji, "🐛")
        XCTAssertEqual(LogLevel.info.emoji, "ℹ️")
        XCTAssertEqual(LogLevel.warning.emoji, "⚠️")
        XCTAssertEqual(LogLevel.error.emoji, "❌")
    }

    func testLogLevelName() {
        XCTAssertEqual(LogLevel.verbose.name, "VERBOSE")
        XCTAssertEqual(LogLevel.debug.name, "DEBUG")
        XCTAssertEqual(LogLevel.info.name, "INFO")
        XCTAssertEqual(LogLevel.warning.name, "WARNING")
        XCTAssertEqual(LogLevel.error.name, "ERROR")
    }

    func testDefaultConfiguration() {
        let config = LoggerConfiguration.default
        XCTAssertTrue(config.isEnabled)
        XCTAssertEqual(config.minLevel, .debug)
        XCTAssertTrue(config.showTimestamp)
        XCTAssertTrue(config.showThread)
        XCTAssertTrue(config.showLocation)
        XCTAssertTrue(config.showEmoji)
    }

    func testProductionConfiguration() {
        let config = LoggerConfiguration.production
        XCTAssertTrue(config.isEnabled)
        XCTAssertEqual(config.minLevel, .warning)
        XCTAssertFalse(config.showTimestamp)
        XCTAssertFalse(config.showThread)
    }

    func testDevelopmentConfiguration() {
        let config = LoggerConfiguration.development
        XCTAssertTrue(config.isEnabled)
        XCTAssertEqual(config.minLevel, .verbose)
        XCTAssertTrue(config.showTimestamp)
        XCTAssertTrue(config.showThread)
    }

    func testDisableLogging() {
        Logger.disable()
        XCTAssertFalse(Logger.isEnabled)

        Logger.enableAll()
        XCTAssertTrue(Logger.isEnabled)
        XCTAssertEqual(Logger.minLevel, .verbose)
    }

    func testModeSwitch() {
        Logger.useProductionMode()
        XCTAssertEqual(Logger.minLevel, .warning)

        Logger.useDevelopmentMode()
        XCTAssertEqual(Logger.minLevel, .verbose)
    }

    func testMeasure() {
        let result = Logger.measure(name: "Test") {
            return 42
        }
        XCTAssertEqual(result, 42)
    }

    func testMeasureWithThrow() {
        enum TestError: Error { case test }

        XCTAssertThrowsError(try Logger.measure(name: "Throwing") {
            throw TestError.test
        })
    }

    func testGlobalAlias() {
        // Log should be the same as Logger
        XCTAssertTrue(Log.isEnabled == Logger.isEnabled)
    }

    func testEnvironmentDetection() {
        // These should return Bool without crashing
        _ = Logger.isDebuggerAttached
        _ = Logger.isSimulator
    }

    func testConditionalLogging() {
        // Should not crash
        Logger.if(true, "Condition is true")
        Logger.if(false, "This should not log")
    }
}
