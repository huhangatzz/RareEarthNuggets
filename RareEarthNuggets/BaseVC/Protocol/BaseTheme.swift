//
//  BaseTheme.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/31.
//

import Foundation
import RxTheme
import SVProgressHUD

/// 主题协议，定义应用的主题颜色规范
protocol BaseTheme {
    /// 背景颜色
    var backgroundColor: UIColor { get }

    /// 文本颜色
    var textColor: UIColor { get }
}

/// 浅色主题配置
struct LightTheme: BaseTheme {
    let backgroundColor = UIColor.white
    let textColor = UIColor.black
}

/// 深色主题配置
struct DarkTheme: BaseTheme {
    let backgroundColor = UIColor.black
    let textColor = UIColor.white
}

/// 跟随系统时使用动态颜色。
struct SystemTheme: BaseTheme {
    let backgroundColor = UIColor.systemBackground
    let textColor = UIColor.label
}

/// 主题类型枚举
///
/// 使用 `RxTheme` 库实现主题切换功能
enum ThemeType: String, CaseIterable {
    /// 跟随系统外观
    case system

    /// 浅色主题
    case light

    /// 深色主题
    case dark

    var title: String {
        switch self {
        case .system: return "默认"
        case .light: return "浅色"
        case .dark: return "暗黑"
        }
    }

    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system: return .unspecified
        case .light: return .light
        case .dark: return .dark
        }
    }
}

extension ThemeType: ThemeProvider {
    /// 当前主题类型对应的主题对象
    var associatedObject: BaseTheme {
        switch self {
        case .system:
            return SystemTheme()
        case .light:
            return LightTheme()
        case .dark:
            return DarkTheme()
        }
    }
}

/// 主题服务实例
///
/// 通过此服务可以切换当前应用的主题
///
/// # 示例
/// ```swift
/// // 切换到深色主题
/// themeService.switch(.dark)
///
/// // 切换到浅色主题
/// themeService.switch(.light)
/// ```
let themeService = ThemeType.service(initial: ThemeType.current)

extension ThemeType {
    private static let storageKey = "app.theme.type"

    /// 当前保存的主题；旧版本没有保存值时默认跟随系统。
    static var current: ThemeType {
        guard let rawValue = UserDefaults.standard.string(forKey: storageKey) else {
            return .system
        }
        return ThemeType(rawValue: rawValue) ?? .system
    }

    /// 保存并立即应用到所有已连接窗口。
    static func apply(_ type: ThemeType) {
        UserDefaults.standard.set(type.rawValue, forKey: storageKey)
        themeService.switch(type)

        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .forEach { $0.overrideUserInterfaceStyle = type.interfaceStyle }

        SVProgressHUD.styleSetting()
    }

    /// Scene 创建窗口时恢复已经保存的主题。
    static func applyCurrent(to window: UIWindow) {
        window.overrideUserInterfaceStyle = current.interfaceStyle
    }
}

/// 切换当前主题
///
/// 在浅色主题和深色主题之间切换
func themeTriggered() {
    switch themeService.type {
    case .system:
        ThemeType.apply(.light)
    case .light:
        ThemeType.apply(.dark)
    case .dark:
        ThemeType.apply(.system)
    }
}

/// 触觉反馈类型
///
/// 使用 `UINotificationFeedbackGenerator` 提供用户反馈
enum Haptics {
    /// 成功反馈
    case success
    
    /// 警告反馈
    case warning
    
    /// 错误反馈
    case error
}

extension Haptics {
    /// 执行触觉反馈
    /// 根据当前枚举值触发相应的系统触觉反馈
    func feedback() {
        let generator = UINotificationFeedbackGenerator()
        switch self {
        case .success:
            generator.notificationOccurred(.success)
        case .warning:
            generator.notificationOccurred(.warning)
        case .error:
            generator.notificationOccurred(.error)
        }
    }
}
