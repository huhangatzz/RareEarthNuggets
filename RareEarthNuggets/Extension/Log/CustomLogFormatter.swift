//
//  CustomLogFormatter.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import Foundation
import CocoaLumberjack

/// 自定义日志格式化器，输出格式：[时间] [级别] [context] 日志内容
class CustomLogFormatter: NSObject, DDLogFormatter {
    
    // MARK: - 常量
    private static let dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
    private static let threadDictKey = "CustomLogFormatter_DateFormatter"
    
    // MARK: - DDLogFormatter 协议方法（不可改名，框架调用）
    func format(message logMessage: DDLogMessage) -> String? {
        let formatter = self.dateFormatterForCurrentThread()
        let timestamp = formatter.string(from: logMessage.timestamp)
        let logLevel = resolveLogLevelName(from: logMessage.flag)
        let context = logMessage.context
        let content = logMessage.message
        
        return "[\(timestamp)] [\(logLevel)] [\(context)] \(content)"
    }
    
    // MARK: - 私有辅助方法
    /// 获取当前线程专属 DateFormatter，多线程安全
    private func dateFormatterForCurrentThread() -> DateFormatter {
        let threadDict = Thread.current.threadDictionary
        if let formatter = threadDict[CustomLogFormatter.threadDictKey] as? DateFormatter {
            return formatter
        }
        let formatter = DateFormatter()
        formatter.dateFormat = CustomLogFormatter.dateFormat
        threadDict[CustomLogFormatter.threadDictKey] = formatter
        return formatter
    }
    
    /// 将 DDLogFlag 枚举转换为可读字符串
    /// - Parameter flag: 日志标记（OptionSet，可能多个flag组合）
    /// - Returns: 大写日志级别字符串
    private func resolveLogLevelName(from flag: DDLogFlag) -> String {
        switch flag {
        case .error:
            return "ERROR"
        case .warning:
            return "WARNING"
        case .info:
            return "INFO"
        case .debug:
            return "DEBUG"
        case .verbose:
            return "VERBOSE"
        default:
            // 处理组合flag，优先匹配高优先级级别
            if flag.contains(.error) {
                return "ERROR"
            } else if flag.contains(.warning) {
                return "WARNING"
            } else if flag.contains(.info) {
                return "INFO"
            } else if flag.contains(.debug) {
                return "DEBUG"
            } else if flag.contains(.verbose) {
                return "VERBOSE"
            } else {
                return "UNKNOWN"
            }
        }
    }
}
