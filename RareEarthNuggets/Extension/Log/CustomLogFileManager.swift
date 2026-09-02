//
//  CustomLogFileManager.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import Foundation
import CocoaLumberjack

class CustomLogFileManager: NSObject, DDLogFileManager {
    
    // MARK: - 配置常量
    /// 最大保留日志文件数量
    var maximumNumberOfLogFiles: UInt = 7
    /// 日志磁盘配额 10MB
    var logFilesDiskQuota: UInt64 = 10 * 1024 * 1024
    /// 日志存储目录路径
    var logsDirectory: String
    
    // MARK: - 协议实现属性
    var unsortedLogFilePaths: [String] {
        do {
            let fileNames = try FileManager.default.contentsOfDirectory(atPath: logsDirectory)
            let filePaths = fileNames.map {
                URL(fileURLWithPath: logsDirectory).appendingPathComponent($0).path
            }
            return filePaths
        } catch {
            DDLogError("CustomLogFileManager：读取日志目录失败：\(error.localizedDescription)")
            return []
        }
    }
    
    var unsortedLogFileNames: [String] {
        unsortedLogFilePaths.map { URL(fileURLWithPath: $0).lastPathComponent }
    }
    
    var unsortedLogFileInfos: [DDLogFileInfo] {
        unsortedLogFilePaths.map { DDLogFileInfo(filePath: $0) }
    }
    
    var sortedLogFilePaths: [String] {
        /// 按文件名内时间戳降序排序（新日志在前，旧日志在后）
        let paths = unsortedLogFilePaths
        let pathWithTimestamp = paths.compactMap { path -> (path: String, timestamp: TimeInterval)? in
            let fileName = URL(fileURLWithPath: path).lastPathComponent
            let parts = fileName.components(separatedBy: "_")
            guard parts.count >= 2 else {
                return nil
            }
            let timestampStr = parts.dropFirst().joined(separator: "_")
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
            guard let date = formatter.date(from: timestampStr) else {
                return nil
            }
            return (path, date.timeIntervalSince1970)
        }
        
        let sorted = pathWithTimestamp.sorted { $0.timestamp > $1.timestamp }
        return sorted.map { $0.path }
    }
    
    var sortedLogFileNames: [String] {
        sortedLogFilePaths.map { URL(fileURLWithPath: $0).lastPathComponent }
    }
    
    var sortedLogFileInfos: [DDLogFileInfo] {
        sortedLogFilePaths.map { DDLogFileInfo(filePath: $0) }
    }
    
    // MARK: - Init
    override init() {
        let documentsDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
        logsDirectory = URL(fileURLWithPath: documentsDir).appendingPathComponent("Logs").path
        super.init()
        
        do {
            try FileManager.default.createDirectory(atPath: logsDirectory, withIntermediateDirectories: true, attributes: nil)
        } catch {
            DDLogError("创建日志目录失败：\(error.localizedDescription)")
        }
    }
    
    // MARK: - DDLogFileManager 协议方法（不可改名，框架调用）
    func newLogFileName() -> String {
        /// 文件名格式：AppName_yyyy‑MM‑dd_HH‑mm‑ss.log
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timeStr = formatter.string(from: Date())
        let appName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? "Unknown"
        return "\(appName)_\(timeStr).log"
    }
    
    func createNewLogFile() throws -> String {
        let fileName = newLogFileName()
        let filePath = URL(fileURLWithPath: logsDirectory).appendingPathComponent(fileName).path
        FileManager.default.createFile(atPath: filePath, contents: nil, attributes: nil)
        return filePath
    }
    
    func deleteOldLogFiles() {
        pruneExcessLogFiles()
    }
    
    func nextOlderPath(_ filePath: String?) -> String? {
        guard let filePath = filePath else { return nil }
        guard let index = sortedLogFilePaths.firstIndex(of: filePath) else { return nil }
        let nextIndex = index + 1
        guard nextIndex < sortedLogFilePaths.count else { return nil }
        return sortedLogFilePaths[nextIndex]
    }
    
    // MARK: - 内部辅助方法（重命名）
    /// 清理超出配额/数量限制的旧日志文件
    private func pruneExcessLogFiles() {
        var fileList = sortedLogFilePaths.map { ($0, fetchFileSize(at: $0)) }
        var totalBytes = fileList.reduce(UInt64(0)) { $0 + $1.1 }
        
        // sortedLogFilePaths 新文件在前，popLast() 删除最旧文件
        while totalBytes > logFilesDiskQuota || fileList.count > Int(maximumNumberOfLogFiles) {
            guard let (filePath, fileSize) = fileList.popLast() else { break }
            do {
                try FileManager.default.removeItem(atPath: filePath)
                totalBytes = totalBytes >= fileSize ? totalBytes - fileSize : 0
                DDLogInfo("清理旧日志文件：\(filePath)")
            } catch {
                DDLogError("删除旧日志失败：\(filePath), error:\(error.localizedDescription)")
            }
        }
    }
    
    /// 获取文件字节大小
    private func fetchFileSize(at filePath: String) -> UInt64 {
        do {
            let attrs = try FileManager.default.attributesOfItem(atPath: filePath)
            return attrs[.size] as? UInt64 ?? 0
        } catch {
            DDLogError("获取文件大小失败：\(filePath), error:\(error.localizedDescription)")
            return 0
        }
    }
}
