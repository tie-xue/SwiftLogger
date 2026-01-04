Pod::Spec.new do |s|
  s.name             = 'SwiftLogger'
  s.version          = '1.0.0'
  s.summary          = 'A lightweight, production-safe logging framework for iOS/macOS'
  s.description      = <<-DESC
    SwiftLogger provides a simple, performant logging solution with:
    - Automatic debugger detection for smart async/sync output
    - Five log levels (verbose/debug/info/warning/error)
    - Configurable formatting (timestamps, thread info, location)
    - Performance measurement utilities
    - Custom destination support for log forwarding
    - Zero dependencies
  DESC

  s.homepage         = 'https://github.com/tie-xue/SwiftLogger'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'tie-xue' => 'hotbloodre@gmail.com' }
  s.source           = { :git => 'https://github.com/tie-xue/SwiftLogger.git', :tag => s.version.to_s }

  s.ios.deployment_target = '12.0'
  s.osx.deployment_target = '10.14'
  s.tvos.deployment_target = '12.0'
  s.watchos.deployment_target = '5.0'

  s.swift_version    = '5.0'
  s.source_files     = 'Sources/SwiftLogger/**/*'
end
