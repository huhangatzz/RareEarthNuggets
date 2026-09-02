//
//  UIApplication+Extension.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import UIKit

extension UIApplication {
    
    //代理
    static var appDelegate: AppDelegate? { UIApplication.shared.delegate as? AppDelegate }
    
    //获取主窗口
    var mainWindow: UIWindow? {
        let scenes = connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .sorted { lhs, rhs in
                lhs.activationState.windowPriority < rhs.activationState.windowPriority
            }

        if let keyWindow = scenes.lazy.flatMap(\.windows).first(where: \.isKeyWindow) {
            return keyWindow
        }

        return scenes.lazy
            .flatMap(\.windows)
            .first { !$0.isHidden && $0.alpha > 0 && $0.windowLevel == .normal }
    }
}

private extension UIScene.ActivationState {
    var windowPriority: Int {
        switch self {
        case .foregroundActive: return 0
        case .foregroundInactive: return 1
        case .background: return 2
        case .unattached: return 3
        @unknown default: return 4
        }
    }
}
