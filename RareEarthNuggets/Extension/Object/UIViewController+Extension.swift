//
//  UIViewController+Extension.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/27.
//

import UIKit

extension UIViewController {
    /// 展示一个可复用的确认弹窗。
    ///
    /// 这里只封装通用 UI；确认后的业务逻辑由调用方传入，避免基类感知具体业务。
    @discardableResult
    func presentConfirmationAlert(
        title: String = "提示",
        message: String,
        confirmTitle: String = "确定",
        cancelTitle: String = "取消",
        confirmStyle: UIAlertAction.Style = .default,
        onConfirm: @escaping () -> Void
    ) -> UIAlertController {
        let alertController = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alertController.addAction(UIAlertAction(title: cancelTitle, style: .cancel))
        alertController.addAction(
            UIAlertAction(title: confirmTitle, style: confirmStyle) { _ in
                onConfirm()
            }
        )
        present(alertController, animated: true)
        return alertController
    }
}

extension UIViewController {
    /// push到目标控制器,并通过类名进行定向移除导航控制器中的栈内控制器
    /// - Parameters:
    ///   - viewController: 目标控制器
    ///   - animated: 是否有动画效果
    ///   - removeViewControllerClassNameList: 需要移除控制器名称的数组
    ///   - isRemoveSelf: 是否移除触发push方法的当前控制器
    func pushViewController(_ viewController: UIViewController, animated: Bool, removeViewControllerClassNameList: [String] = [], isRemoveSelf: Bool = true) {
        
        navigationController?.pushViewController(viewController, animated: animated)
        var removeList = removeViewControllerClassNameList
        if isRemoveSelf {
            removeList.append(self.className)
        }
        navigationController?.removeViewControllerByClassNames(removeList, animated: false)
    }
    
    /// 用于通过类名进行定向pop
    /// - Parameters:
    ///   - className: pop回退到的控制器名称
    ///   - animated: 是否有动画效果
    ///   - completion: pop完成后的回调
    func popToViewController(className: String, animated: Bool, completion: ((Bool) -> Void)? = nil) {
        
        var isPoped = false
        
        for vc in self.navigationController?.viewControllers ?? [] where vc.className == className {
            navigationController?.popToViewController(vc, animated: animated)
            isPoped = true
            completion?(true)
            break
        }
        
        if !isPoped {
            navigationController?.popViewController(animated: animated)
            completion?(false)
        }
    }
}
