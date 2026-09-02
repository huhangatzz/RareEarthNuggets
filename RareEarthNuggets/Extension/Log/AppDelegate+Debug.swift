//
//  AppDelegate+Debug.swift
//  RareEarthNuggets
//  悬浮小球可以所有 Moya/AFNetworking 的接口请求、响应、请求头、返回 JSON 全部可视化查看
//  Created by huhang on 2025/8/27.
//

import Foundation

#if DEBUG
import CocoaDebug
#endif

extension AppDelegate {
    func setupDebugTools() {
        #if DEBUG
            CocoaDebug.enable()
        #endif
    }
}
