//
//  ResponseInterceptorPlugin.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation
import Moya

// MARK: - 响应异常拦截器插件
class ResponseInterceptorPlugin: PluginType {
    private let onBusinessError: (String) -> Void
    
    init(onBusinessError: @escaping (String) -> Void = { _ in }) {
        self.onBusinessError = onBusinessError
    }
    
    func process(_ result: Swift.Result<Moya.Response, MoyaError>, target: TargetType) -> Swift.Result<Moya.Response, MoyaError> {
        
        switch result {
        case .success(let response):
            if let dictionary = response.dictionary,
               let errorCode = dictionary["errorCode"] as? Int,
               errorCode != 0,
               let message = dictionary["errorMsg"] as? String,
                message.isNotEmpty {
                    DispatchQueue.main.async { [onBusinessError] in
                        onBusinessError(message)
                    }

                    // Moya 没有独立的业务错误类型，保留原响应供上层解析。
                    return .failure(.statusCode(response))
            } else {
                return result
            }
        case .failure:
            return result
        }
    }
}

extension ResponseInterceptorPlugin {
    /// 错误的服务端业务编码
    static let errorServerCodes = [-1]
}
