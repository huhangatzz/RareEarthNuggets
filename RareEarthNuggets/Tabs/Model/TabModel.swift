//
//  TabModel.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/31.
//

import Foundation

struct TabModel: Codable {
    let children: [TabModel]?
    let courseId: Int?
    let id: Int?
    let name: String?
    let order: Int?
    let parentChapterId: Int?
    let userControlSetTop: Bool?
    let visible: Int?
}
