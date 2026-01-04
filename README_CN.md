# SwiftLogger

[English](README.md) | [中文](README_CN.md)

轻量级、生产环境安全的 iOS/macOS 日志框架。

## 功能特性

- **智能异步输出**：调试器连接时自动使用异步日志，防止阻塞
- **5 级日志**：verbose、debug、info、warning、error
- **可配置输出**：时间戳、线程信息、文件/行号定位、Emoji
- **性能测量**：内置 `measure` 函数用于代码块计时
- **自定义输出目标**：支持转发到文件、网络、分析系统
- **零依赖**：纯 Foundation 实现
- **跨平台**：iOS、macOS、tvOS、watchOS

## 系统要求

- iOS 12.0+ / macOS 10.14+ / tvOS 12.0+ / watchOS 5.0+
- Swift 5.0+

## 安装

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

## 使用方法

### 基本日志

```swift
import SwiftLogger

// 直接使用 Logger 枚举
Logger.verbose("详细追踪信息")
Logger.debug("调试信息")
Logger.info("一般信息")
Logger.warning("警告信息")
Logger.error("错误发生")

// 或使用全局便捷别名
Log.debug("这样也可以！")
```

### 输出示例

```
[14:32:15.123] [Main] 🐛 [DEBUG] [MyFile.swift:42] myFunction() -> 调试信息
[14:32:15.125] [T:12345] ⚠️ [WARNING] [MyFile.swift:45] myFunction() -> 警告！
```

### 配置

```swift
// 使用预设配置
Logger.useDevelopmentMode()  // 全部日志，完整详情
Logger.useProductionMode()   // 仅警告和错误

// 或自定义配置
Logger.configuration = LoggerConfiguration(
    isEnabled: true,
    minLevel: .info,
    showTimestamp: true,
    showThread: false,
    showLocation: true,
    showEmoji: true,
    dateFormat: "HH:mm:ss"
)

// 快捷开关
Logger.isEnabled = false      // 禁用所有日志
Logger.minLevel = .warning    // 仅警告和错误
```

### 性能测量

```swift
// 测量执行时间
let result = Logger.measure(name: "数据库查询") {
    database.fetchAllRecords()
}
// 输出: ⏱️ [MEASURE] [File.swift:10] func() -> 数据库查询: 0.0234s
```

### 对象 Dump

```swift
let user = User(name: "张三", age: 30)
Logger.dump(user, name: "当前用户")
// 输出: 🔍 [DUMP] [File.swift:15] func() -> 当前用户:
// ▿ User
//   - name: "张三"
//   - age: 30
```

### 条件日志

```swift
Logger.if(debugMode, level: .debug, "调试模式已启用")
```

### 自定义输出目标

将日志转发到自定义处理器：

```swift
struct FileDestination: LogDestination {
    let fileURL: URL

    func log(level: LogLevel, message: String, file: String, line: Int, function: String, timestamp: Date) {
        let entry = "[\(timestamp)] [\(level.name)] \(message)\n"
        // 写入文件...
    }
}

Logger.configuration.destinations.append(FileDestination(fileURL: logFileURL))
```

## 日志级别

| 级别 | 用途 | Emoji |
|------|------|-------|
| `.verbose` | 详细追踪 | 💬 |
| `.debug` | 开发调试 | 🐛 |
| `.info` | 一般信息 | ℹ️ |
| `.warning` | 潜在问题 | ⚠️ |
| `.error` | 错误和失败 | ❌ |
| `.none` | 禁用所有日志 | - |

## 性能建议

1. **Autoclosure**：消息参数使用 `@autoclosure` - 昂贵的字符串操作仅在日志实际输出时才执行。

2. **调试器异步**：当 Xcode 调试器连接时，日志异步写入以防止阻塞主线程。

3. **级别过滤**：在生产环境设置适当的 `minLevel` 以跳过不必要的日志处理。

```swift
// 这个昂贵操作仅在 debug 级别启用时运行
Logger.debug("用户数据: \(expensiveJSONSerialization(user))")
```

## 许可证

MIT License - 详见 [LICENSE](LICENSE)
