//
//  Api.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation

enum Api {
    #if DEBUG // 测试环境
    nonisolated static let baseUrlStr = "https://www.wanandroid.com/"
    #else// 正式环境
    nonisolated static let baseUrlStr = "https://www.wanandroid.com/"
    #endif
}

extension Api {
    //nonisolated 标记一个函数/属性，不参与actor的隔离，可以在actor外部直接调用，不需要await
    // 统一解析基础 URL，避免每个 Target 重复强制解包。
    nonisolated static let baseURL: URL = makeURL(from: baseUrlStr)
    
    nonisolated private static func makeURL(from value: String) -> URL {
        guard let url = URL(string: value) else {
            return URL(fileURLWithPath: "/")
        }
        return url
    }
}

// 首页
extension Api {
    enum Home {
        static let banner = "banner/json"
        static let topArticle = "article/top/json"
        static let normalArticle = "article/list/"
    }
}

/// 项目、公众号、体系分页
extension Api {
    enum Project {
        static let tags = "project/tree/json"
        static let tagList = "project/list/"
    }

    enum PublicNumber {
        static let tags = "wxarticle/chapters/json"
        static let tagList = "wxarticle/list/"
    }

    enum Tree {
        static let tags = "tree/json"
        static let tagList = "article/list/"
    }
}

/// 我的
extension Api {
    enum My {
        static let userCoinInfo = "lg/coin/userinfo/json"
        static let unreadCount = "message/lg/count_unread/json"
    }
}

/// 用户登录注册登出 登录注册为post 登出为get
extension Api {
    enum Account {
        static let login = "user/login"
        static let register = "user/register"
        static let logout = "user/logout/json"
    }
}
