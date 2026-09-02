//
//  ResponseCachePlugin.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation
import Alamofire
import Moya

// MARK: - 写了一个胶水协议,便于让遵守协议的缓存架构都可以进行缓存
protocol ResponseCacheConvertible {
    func loadData(forKey key: String) -> Data?

    func saveData(_ object: Data, forKey key: String)
        
    func clearAllData()

    func clearData(by key: String)
}

/// 只有明确声明允许缓存的 Target 才会写入本地缓存。
protocol ResponseCacheableTarget {
    var allowsResponseCache: Bool { get }

    /// 登录业务应返回稳定的用户标识，防止不同账号复用同一份缓存。
    var responseCacheScope: String { get }
}

extension ResponseCacheableTarget {
    var responseCacheScope: String { "anonymous" }
}

// MARK: - 响应缓存插件
final class ResponseCachePlugin: PluginType {
    
    private let cache: any ResponseCacheConvertible
    
    /// 白名单判断闭包
    private let shouldCache: (TargetType) -> Bool
    
    /// 默认7天
    private let cacheDuration: TimeInterval

    /// 串行队列
    private let queue = DispatchQueue(label: "com.network.cache.plugin")
    
    init(cache: any ResponseCacheConvertible = MMKVResponseCache.shared,
         shouldCache: @escaping (TargetType) -> Bool = {
             $0.method == .get && ($0 as? ResponseCacheableTarget)?.allowsResponseCache == true
         },
         cacheDuration: TimeInterval = 86400 * 7) {
        self.cache = cache
        self.shouldCache = shouldCache
        self.cacheDuration = cacheDuration
    }
    
    func process(_ result: Swift.Result<Moya.Response, MoyaError>, target: TargetType) -> Swift.Result<Moya.Response, MoyaError> {
        
        guard shouldCache(target) else {
            return result
        }

        switch result {
        case .success(let response) where isSuccessful(response):
            saveResponse(response: response, target: target)
            return result
        case .success:
            return result
        case .failure(let error) where error.isTransportFailure:
            if let respone = cachedResponse(for: target) {
                return .success(respone)
            }
            return result
        case .failure:
            return result
        }
    }
    
    func clearResponseCache() {
        queue.sync {
            cache.clearAllData()
        }
    }
    
    private func saveResponse(response: Response, target: TargetType) {
        guard shouldCache(target) else { return }

        let cacheObject = CacheObject(
            data: response.data,
            statusCode: response.statusCode,
            headers: response.response?.allHeaderFields.stringDictionary,
            timestamp: Date().timeIntervalSince1970
        )
        guard let data = try? JSONEncoder().encode(cacheObject) else { return }
        let key = target.responseCacheKey

        queue.async { [weak self] in
            self?.cache.saveData(data, forKey: key)
        }
    }
    
    /// 直接读取未过期的缓存响应，供页面实现“缓存先展示、网络后刷新”。
    func cachedResponse(for target: TargetType) -> Moya.Response? {
        /// 白名单二次校验
        guard shouldCache(target) else { return nil }
        
        let key = target.responseCacheKey
        NSLogDebug("缓存路径: \(key)")
        return queue.sync {
            guard let data = cache.loadData(forKey: key) else { return nil }
            guard let cacheObject = try? JSONDecoder().decode(CacheObject.self, from: data) else {
                cache.clearData(by: key)
                return nil
            }

            /// 检查缓存是否过期
            guard Date().timeIntervalSince1970 - cacheObject.timestamp <= cacheDuration else {
                cache.clearData(by: key)
                return nil
            }

            return Response(
                statusCode: cacheObject.statusCode,
                data: cacheObject.data,
                response: HTTPURLResponse(
                    url: target.baseURL.appendingPathComponent(target.path),
                    statusCode: cacheObject.statusCode,
                    httpVersion: nil,
                    headerFields: cacheObject.headers
                )
            )
        }
    }

    private func isSuccessful(_ response: Response) -> Bool {
        guard (200...299).contains(response.statusCode) else { return false }
        guard let dictionary = response.dictionary,
              let errorCode = dictionary["errorCode"] as? Int else { return true }
        return errorCode == 0
    }
}

private extension Dictionary where Key == AnyHashable, Value == Any {
    var stringDictionary: [String: String] {
        reduce(into: [:]) { result, header in
            result[String(describing: header.key)] = String(describing: header.value)
        }
    }
}

extension ResponseCachePlugin {
    // 缓存数据模型
    nonisolated struct CacheObject: Codable {
        let data: Data
        let statusCode: Int
        let headers: [String: String]?
        let timestamp: TimeInterval
    }
}
