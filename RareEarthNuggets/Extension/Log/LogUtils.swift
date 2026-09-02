//
//  LogUtils.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import Foundation
import CocoaLumberjack

enum LogUtils {
    enum LogType {
        case debug
        case warn
        case error
    }
    
    static var logcat: ((String) -> Void)?
    
    static func debug(_ items: Any...) {
        write(items, type: .debug)
    }
    
    static func warn(_ items: Any...) {
        write(items, type: .warn)
    }

    static func error(_ items: Any...) {
        write(items, type: .error)
    }
}

extension LogUtils {
    fileprivate static func write(_ items: [Any], type: LogType = .debug) {
        let strings = items.map { String(describing: $0) }.joined(separator: ", ")
        logcat?(strings)
        let message = DDLogMessageFormat(stringLiteral: "\(strings)")
        type.log(message: message)
    }
}

extension LogUtils.LogType {
    fileprivate func log(message: DDLogMessageFormat) {
        switch self {
        case .debug:
            DDLogDebug(message)
        case .warn:
            DDLogWarn(message)
        case .error:
            DDLogError(message)
        }
    }
}

/// 全局 Debug 日志方法，Release 构建中不会输出。
public func NSLogDebug(_ items: Any...) {
    #if DEBUG
    LogUtils.write(items, type: .debug)
    #endif
}

/// 仅在Debug模式下打印
public func debugLog(_ items: Any...) {
    let strings = items.map { String(describing: $0) }.joined(separator: ", ")
    let message = DDLogMessageFormat(stringLiteral: "\(strings)")
    DDLogDebug(message)
}
