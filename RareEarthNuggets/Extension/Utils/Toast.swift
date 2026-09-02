//
//  Toast.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/31.
//

import Foundation
import Toast_Swift

/// 全局轻提示工具。
///
/// 业务层只依赖该类型，不直接依赖 Toast-Swift，便于统一样式及后续替换实现。
enum Toast {
    enum Kind {
        case message
        case success
        case warning
        case error
    }

    enum Position {
        case top
        case center
        case bottom
    }

    /// 展示普通文本提示。
    static func show(
        _ message: String,
        kind: Kind = .message,
        position: Position = .center,
        duration: TimeInterval? = nil,
        in view: UIView? = nil,
        completion: ((Bool) -> Void)? = nil
    ) {
        guard !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        DispatchQueue.main.async {
            configureIfNeeded()

            guard let hostView = view ?? UIApplication.shared.mainWindow else { return }
            feedback(for: kind)
            hostView.makeToast(
                message,
                duration: duration ?? displayDuration(for: message),
                position: position.toastPosition,
                image: icon(for: kind),
                completion: completion
            )
        }
    }

    static func success(_ message: String, position: Position = .bottom) {
        show(message, kind: .success, position: position)
    }

    static func warning(_ message: String, position: Position = .bottom) {
        show(message, kind: .warning, position: position)
    }

    static func error(_ message: String, position: Position = .bottom) {
        show(message, kind: .error, position: position)
    }

    /// 隐藏当前 Toast，并清空等待队列。
    static func dismiss(in view: UIView? = nil) {
        DispatchQueue.main.async {
            (view ?? UIApplication.shared.mainWindow)?.hideAllToasts(clearQueue: true)
        }
    }
}

private extension Toast {
    static var isConfigured = false

    static func configureIfNeeded() {
        guard !isConfigured else { return }
        isConfigured = true

        var style = ToastStyle()
        style.backgroundColor = UIColor.black.withAlphaComponent(0.82)
        style.messageColor = .white
        style.messageFont = .systemFont(ofSize: 15, weight: .medium)
        style.messageAlignment = .center
        style.horizontalPadding = 16
        style.verticalPadding = 12
        style.cornerRadius = 10
        style.imageSize = CGSize(width: 20, height: 20)
        style.maxWidthPercentage = 0.86
        style.displayShadow = true
        style.shadowOpacity = 0.16
        style.shadowRadius = 8
        style.shadowOffset = CGSize(width: 0, height: 3)

        ToastManager.shared.style = style
        ToastManager.shared.isQueueEnabled = true
        ToastManager.shared.isTapToDismissEnabled = true
    }

    static func displayDuration(for message: String) -> TimeInterval {
        min(max(TimeInterval(message.count) * 0.08 + 1.2, 2), 4)
    }

    static func icon(for kind: Kind) -> UIImage? {
        let systemName: String?
        switch kind {
        case .message:
            systemName = nil
        case .success:
            systemName = "checkmark.circle.fill"
        case .warning:
            systemName = "exclamationmark.triangle.fill"
        case .error:
            systemName = "xmark.circle.fill"
        }

        return systemName
            .flatMap(UIImage.init(systemName:))?
            .withTintColor(.white, renderingMode: .alwaysOriginal)
    }

    static func feedback(for kind: Kind) {
        switch kind {
        case .message:
            break
        case .success:
            Haptics.success.feedback()
        case .warning:
            Haptics.warning.feedback()
        case .error:
            Haptics.error.feedback()
        }
    }
}

private extension Toast.Position {
    var toastPosition: ToastPosition {
        switch self {
        case .top: .top
        case .center: .center
        case .bottom: .bottom
        }
    }
}
