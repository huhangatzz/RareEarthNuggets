//
//  UIColor+Extension.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import UIKit

extension UIColor {
    // 背景颜色 light为白 dark为黑
    static let defaultBackgroundColor = UIColor(lightThemeColor: .white, darkThemeColor: .black)
    // 文字颜色 light为黑 dark为白
    static let defaultTitleColor = UIColor(lightThemeColor: .black, darkThemeColor: .white)
}

extension UIColor {
    public convenience init(lightThemeColor: UIColor, darkThemeColor: UIColor? = nil) {
        //因为是逃逸闭包并有返回值,所以需要traitCollection -> UIColo这样写
        //只要系统样式有变化,就会执行闭包
        self.init { traitCollection -> UIColor in
            switch traitCollection.userInterfaceStyle {
            case .light:
                return lightThemeColor
            case .unspecified:
                return lightThemeColor
            case .dark:
                return darkThemeColor ?? lightThemeColor
            @unknown default:
                return darkThemeColor ?? lightThemeColor
            }
        }
    }
}
