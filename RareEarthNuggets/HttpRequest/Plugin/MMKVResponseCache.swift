//
//  MMKVResponseCache.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation
import MMKV

// MARK: - MMKV 网络响应缓存
final class MMKVResponseCache: ResponseCacheConvertible {
    static let shared = MMKVResponseCache()

    private enum Constants {
        static let mmapID = "networkResponseCache"
        static let legacySuiteName = "userDefaultsCache"
        static let schemaVersionKey = "__cache_schema_version__"
        static let schemaVersion: UInt32 = 3
    }

    private let storage: MMKV?
    private var fallbackStorage: [String: Data] = [:]
    private let fallbackLock = NSLock()

    private init() {
        storage = MMKV(mmapID: Constants.mmapID)
    }

    func loadData(forKey key: String) -> Data? {
        let key = cacheKey(for: key)
        if let storage {
            return storage.data(forKey: key)
        }
        fallbackLock.lock()
        defer { fallbackLock.unlock() }
        return fallbackStorage[key]
    }

    func saveData(_ data: Data, forKey key: String) {
        let key = cacheKey(for: key)
        if let storage {
            storage.set(data, forKey: key)
            return
        }
        fallbackLock.lock()
        fallbackStorage[key] = data
        fallbackLock.unlock()
    }

    func clearAllData() {
        if let storage {
            storage.clearAll()
            return
        }
        fallbackLock.lock()
        fallbackStorage.removeAll()
        fallbackLock.unlock()
    }

    func clearData(by key: String) {
        let key = cacheKey(for: key)
        if let storage {
            storage.removeValue(forKey: key)
            return
        }
        fallbackLock.lock()
        fallbackStorage.removeValue(forKey: key)
        fallbackLock.unlock()
    }

    /// 清理无法安全复用的旧缓存，并记录当前缓存键版本。
    func migrateLegacyCacheIfNeeded() {
        guard let storage else { return }
        // 旧版缓存没有请求方法、Host 和用户隔离信息，无法安全复用。
        if storage.uint32(forKey: Constants.schemaVersionKey) != Constants.schemaVersion {
            storage.clearAll()
            storage.set(Constants.schemaVersion, forKey: Constants.schemaVersionKey)
        }

        guard let legacyCache = UserDefaults(suiteName: Constants.legacySuiteName) else { return }
        legacyCache.dictionaryRepresentation().keys.forEach(legacyCache.removeObject(forKey:))
    }

    private func cacheKey(for key: String) -> String {
        key.SHA256
    }
}
