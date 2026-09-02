//
//  AccountInfo.swift
//  RxResearch
//
//  Created by huhang on 2025/8/18.
//

import Foundation

struct AccountInfo: Codable {

    let admin: Bool?
    let chapterTops: [Int]?
    var collectIds: [Int]?
    let email: String?
    let icon: String?
    let id: Int?
    let nickname: String?
    /// 仅用于兼容服务端字段；客户端不向模型写入密码。
    let password: String?
    let publicName: String?
    let token: String?
    let type: Int?
    var username: String?
}
