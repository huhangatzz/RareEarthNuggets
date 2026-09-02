//
//  AppDeletate+LogConfig.swift
//  RareEarthNuggets
//  日志配置
//  Created by huhang on 2025/8/26.
//

import Foundation
import CocoaLumberjack
import SSZipArchive

extension AppDelegate {
    
    /// 初始化日志配置（CocoaLumberjack）
    func configureLogging() {
        #if DEBUG
        dynamicLogLevel = .verbose
        #else
        dynamicLogLevel = .warning
        #endif
        
        // 控制台输出
        DDLog.add(DDOSLogger.sharedInstance)
        
        // 文件日志配置
        let fileLogger = DDFileLogger(logFileManager: CustomLogFileManager())
        // 24小时轮转日志
        fileLogger.rollingFrequency = 60 * 60 * 24
        // 最多保留7个日志文件
        fileLogger.logFileManager.maximumNumberOfLogFiles = 7
        fileLogger.logFormatter = CustomLogFormatter()
        
        DDLog.add(fileLogger)
        applicationFileLogger = fileLogger

        #if DEBUG
        DDLogInfo("日志目录：\(fileLogger.logFileManager.logsDirectory)")
        DDLogInfo("日志文件列表：\(fileLogger.logFileManager.sortedLogFilePaths)")
        #endif
    }
    
    /// 打包日志文件为zip压缩包，用于上报
    /// - Returns: 压缩包文件URL，失败返回nil
    /// - 注意：使用完毕后必须调用 `cleanupLogArchive(at:)` 删除临时压缩包
    func createLogArchive() -> URL? {
        guard let fileLogger = applicationFileLogger else {
            DDLogWarn("applicationFileLogger 未初始化，无法打包日志")
            return nil
        }
        
        let logFilePaths = fileLogger.logFileManager.sortedLogFilePaths
        guard !logFilePaths.isEmpty else {
            DDLogInfo("没有可用日志文件，跳过打包")
            return nil
        }
        
        let timestamp = Int(Date().timeIntervalSince1970)
        let archiveFileName = "AppLogs_\(timestamp).zip"
        
        let logDirectoryURL = URL(fileURLWithPath: fileLogger.logFileManager.logsDirectory)
        let archiveURL = logDirectoryURL
            .deletingLastPathComponent()
            .appendingPathComponent(archiveFileName)
        
        let isSuccess = SSZipArchive.createZipFile(atPath: archiveURL.path, withFilesAtPaths: logFilePaths)
        
        if isSuccess {
            DDLogInfo("日志压缩包生成成功：\(archiveURL.path)")
            return archiveURL
        } else {
            DDLogError("日志压缩包生成失败")
            return nil
        }
    }
    
    /// 删除日志压缩包（上传完成后调用）
    /// - Parameter archiveURL: createLogArchive()返回的压缩包URL
    func cleanupLogArchive(at archiveURL: URL) {
        do {
            try FileManager.default.removeItem(at: archiveURL)
            DDLogInfo("日志压缩包已删除：\(archiveURL.path)")
        } catch {
            DDLogError("删除日志压缩包失败：\(error.localizedDescription)")
        }
    }
}
