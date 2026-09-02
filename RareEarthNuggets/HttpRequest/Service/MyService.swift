//
//  MyService.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/31.
//

import Foundation
import Moya
import Alamofire

enum MyService {
    case userCoinInfo
    case unreadCount
}

extension MyService: TargetType {
    var baseURL: URL {
        Api.baseURL
    }
    
    var path: String {
        switch self {
        case .userCoinInfo:
            return Api.My.userCoinInfo
        case .unreadCount:
            return Api.My.unreadCount
        }
    }
    
    var method: Moya.Method {
        return .get
    }
    
    var task: Task {
        return .requestPlain
    }
    
    var headers: [String: String]? {
        return ["showLoading": "false"]
    }
}
