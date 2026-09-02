//
//  HomeService.swift
//  RareEarthNuggets
//  主页接口请求
//  Created by huhang on 2025/8/28.
//

import Foundation
import Moya
import Alamofire

enum HomeService {
    case banner
    case topArticle
    case normalArticle(_ page: Int, showLoading: Bool)
}

extension HomeService: TargetType {
    var baseURL: URL {
        Api.baseURL
    }
    
    var path: String {
        switch self {
        case .banner:
            return Api.Home.banner
        case .topArticle:
            return Api.Home.topArticle
        case .normalArticle(let page, _):
            return Api.Home.normalArticle + page.toString + "/json"
        }
    }
    
    var method: Moya.Method {
        return .get
    }
    
    var task: Moya.Task {
        return .requestPlain
    }
    
    var headers: [String : String]? {
        switch self {
        case .banner, .topArticle:
            return ["showLoading": "false"]
        case .normalArticle(_, let showLoading):
            return ["showLoading": showLoading.description]
        }
    }
}

// 是否做缓存
extension HomeService: ResponseCacheableTarget {
    var allowsResponseCache: Bool {
        return true
    }
}
