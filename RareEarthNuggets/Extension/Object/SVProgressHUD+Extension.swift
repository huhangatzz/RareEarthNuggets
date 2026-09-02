//
//  SVProgressHUD+Extension.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import Foundation
import SVProgressHUD

//展示活动提示器
extension SVProgressHUD {
    static func setting() {
        SVProgressHUD.setImageViewSize(.zero)
        styleSetting()
        SVProgressHUD.setDefaultMaskType(.clear)
        SVProgressHUD.setMinimumDismissTimeInterval(3)
    }
    
    static func styleSetting() {
        UIApplication.shared.mainWindow?.traitCollection.isDark == true
            ? SVProgressHUD.setDefaultStyle(.light)
            : SVProgressHUD.setDefaultStyle(.dark)
    }
}

extension SVProgressHUD: HUDProtocol {
    
    static func beginLoading() {
        SVProgressHUD.setDefaultMaskType(.clear)
        SVProgressHUD.show()
    }
    
    static func stopLoading() {
        SVProgressHUD.dismiss()
    }
    
    static func showText(_ text: String) {
        SVProgressHUD.show(UIImage(), status: text)
    }
}
