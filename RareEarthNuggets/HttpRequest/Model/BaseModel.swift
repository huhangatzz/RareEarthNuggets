//
//  BaseModel.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation

// 所有接口公共模型
struct BaseModel<T: Codable>: Codable {
    let data: T?
    let errorCode: Int?
    let errorMsg: String?
}

extension BaseModel {
    // 是否请求成功
    var isSuccess: Bool { errorCode == 0 }
}
