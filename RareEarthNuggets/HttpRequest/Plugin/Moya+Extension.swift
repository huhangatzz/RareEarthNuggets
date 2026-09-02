//
//  Moya+Extension.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation
import Alamofire
import Moya

extension TargetType {
    var responseCacheKey: String {
        let scope = (self as? ResponseCacheableTarget)?.responseCacheScope ?? "anonymous"
        return "\(scope)|\(method.rawValue)|\(baseURL.absoluteString)|\(path)|\(task.parametersString)"
    }
}

extension MoyaError {
    var isTransportFailure: Bool {
        guard case let .underlying(error, response) = self,
              response == nil else {
            return false
        }

        if let urlError = error as? URLError {
            return urlError.isCacheFallbackEligible
        }

        guard let afError = error.asAFError,
              case let .sessionTaskFailed(underlyingError) = afError,
              let urlError = underlyingError as? URLError else {
            return false
        }
        return urlError.isCacheFallbackEligible
    }
}

extension Moya.Task {
    var parametersString: String {
        switch self {
        case .requestPlain:
            return ""
        case .requestData(let data):
            return "data:\(data.SHA256)"
        case .requestJSONEncodable(let encodable):
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            return encodedIdentifier(encodable, encoder: encoder)
        case .requestCustomJSONEncodable(let encodable, let encoder):
            return encodedIdentifier(encodable, encoder: encoder)
        case .requestParameters(let parameters, _):
            return jsonIdentifier(parameters)
        case .requestCompositeData(let bodyData, let urlParameters):
            return "url:\(jsonIdentifier(urlParameters))|body:\(bodyData.SHA256)"
        case .requestCompositeParameters(let bodyParameters, _, let urlParameters):
            return "url:\(jsonIdentifier(urlParameters))|body:\(jsonIdentifier(bodyParameters))"
        /// 这里认为上传下载的response不需要通过入参进行数据缓存没有差异化
        case .uploadFile, .uploadMultipart, .uploadCompositeMultipart, .downloadDestination, .downloadParameters:
            return ""
        }
    }

    private func encodedIdentifier(_ value: Encodable, encoder: JSONEncoder) -> String {
        guard let data = try? encoder.encode(value) else {
            return "encoding-failed:\(String(reflecting: type(of: value)))"
        }
        return "json:\(data.SHA256)"
    }

    private func jsonIdentifier(_ value: Any) -> String {
        guard JSONSerialization.isValidJSONObject(value),
              let data = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys]) else {
            return "serialization-failed:\(String(reflecting: type(of: value)))"
        }
        return "json:\(data.SHA256)"
    }
}

private extension URLError {
    var isCacheFallbackEligible: Bool {
        switch code {
        case .timedOut,
             .cannotFindHost,
             .cannotConnectToHost,
             .networkConnectionLost,
             .dnsLookupFailed,
             .notConnectedToInternet,
             .internationalRoamingOff,
             .callIsActive,
             .dataNotAllowed:
            return true
        default:
            return false
        }
    }
}

/// 对Moya的Response做只读属性的扩展,打印漂亮的json
extension Moya.Response {
    /// json打印
    var prettyPrintJSON: String {
        if let json = try? JSONSerialization.jsonObject(with: data, options: .mutableContainers),
           let jsonData = try? JSONSerialization.data(withJSONObject: json, options: .prettyPrinted),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            return jsonString
        }
        return ""
    }
    
    var any: Any? {
        try? JSONSerialization.jsonObject(with: data, options: .mutableContainers)
    }
    
    var array: [Any]? {
        any as? [Any]
    }
    
    var dictionary: [String: Any]? {
        any as? [String: Any]
    }
}
