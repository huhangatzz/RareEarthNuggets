//
//  AppIconType.swift
//  RxResearch
//
//  Created by huhang on 2025/8/24.
//

import Foundation

enum AppIconType: CaseIterable {
    case primary
    case flutterStyle
}

extension AppIconType {
    /// `nil` 表示恢复应用的主图标；非空值必须与备用 App Icon 资源名称一致。
    var iconName: String? {
        switch self {
        case .primary:
            return nil
        case .flutterStyle:
            return "AppIcon-Flutter"
        }
    }
    
    var title: String {
        switch self {
        case .primary:
            return "默认"
        case .flutterStyle:
            return "Flutter风格"
        }
    }

    func isSelected(alternateIconName: String?) -> Bool {
        iconName == alternateIconName
    }
}
