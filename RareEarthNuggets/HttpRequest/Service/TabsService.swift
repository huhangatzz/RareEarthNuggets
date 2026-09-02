//
//  TabsService.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation
import Alamofire
import Moya

// 统一管理分段页面的标签和文章列表接口。
enum TabsService {
    case tags(TagType, showLoading: Bool)
    case articles(type: TagType, tabID: Int, page: Int, showLoading: Bool)
}

extension TabsService: TargetType {
    var baseURL: URL {
        Api.baseURL
    }

    var path: String {
        switch self {
        case .tags(let type, _):
            switch type {
            case .project: return Api.Project.tags
            case .publicNumber: return Api.PublicNumber.tags
            case .tree: return Api.Tree.tags
            }
        case .articles(let type, let tabID, let page, _):
            switch type {
            case .project: return Api.Project.tagList + page.toString + "/json"
            case .publicNumber: return Api.PublicNumber.tagList + tabID.toString + "/" + page.toString + "/json"
            case .tree: return Api.Tree.tagList + page.toString + "/json"
            }
        }
    }

    var method: Moya.Method { .get }

    var sampleData: Data { Data() }

    var task: Task {
        switch self {
        case .tags, .articles(type: .publicNumber, tabID: _, page: _, showLoading: _):
            return .requestPlain
        case .articles(type: _, let tabID, _, _):
            return .requestParameters(parameters: ["cid": tabID], encoding: URLEncoding.default)
        }
    }

    var headers: [String: String]? {
        let showLoading: Bool
        switch self {
        case .tags(_, let value), .articles(type: _, tabID: _, page: _, showLoading: let value):
            showLoading = value
        }
        return ["showLoading": showLoading.description]
    }
}

//是否做缓存
extension TabsService: ResponseCacheableTarget {
    var allowsResponseCache: Bool { true }
}
