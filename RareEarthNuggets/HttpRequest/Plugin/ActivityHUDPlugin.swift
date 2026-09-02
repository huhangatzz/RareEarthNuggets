//
//  ActivityHUDPlugin.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation
import Moya
import RxCocoa
import SVProgressHUD

/// loading开始与取消插件
let activityHUDPlugin = NetworkActivityPlugin { state, targetType in
    if let showLoading = targetType.headers?["showLoading"],
       showLoading == "false" {
        return
    }

    switch state {
    case .began:
        DispatchQueue.main.async {
            ActivityHUDPlugin.shared.begin()
        }
    case .ended:
        DispatchQueue.main.async {
            ActivityHUDPlugin.shared.end()
        }
    }
}

@MainActor
private final class ActivityHUDPlugin {
    static let shared = ActivityHUDPlugin()

    private var requestCount = 0
    private var isDisplaying = false

    func begin() {
        requestCount += 1
        guard !isDisplaying else { return }
        isDisplaying = true
        SVProgressHUD.beginLoading()
    }

    func end() {
        requestCount = max(0, requestCount - 1)
        guard requestCount == 0, isDisplaying else { return }
        isDisplaying = false
        SVProgressHUD.stopLoading()
    }
}
