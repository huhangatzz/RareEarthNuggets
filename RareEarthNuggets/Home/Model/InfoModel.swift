//
//  InfoModel.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation

/// 单个信息模型,用于首页,项目,公众号
struct InfoModel: Codable {
    var id: Int?
    
    let adminAdd: Bool?
    let apkLink: String?
    let audit: Int?
    let author: String?
    let canEdit: Bool?
    let chapterId: Int?
    let chapterName: String?
    let collect: Bool?
    let courseId: Int?
    let desc: String?
    let descMd: String?
    let envelopePic: String?
    let fresh: Bool?
    var link: String?
    var originId: Int?
    var title: String?
    
    let niceDate: String?
    let niceShareDate: String?
    let origin: String?

    let prefix: String?
    let projectLink: String?
    let publishTime: Int?
    let selfVisible: Int?
    let shareDate: Int?
    let shareUser: String?
    let superChapterId: Int?
    let superChapterName: String?
    let tags: [Tag]?

    let type: Int?
    let userId: Int?
    let visible: Int?
    let zan: Int?
}

struct Tag: Codable {
    let name: String?
    let url: String?
}
