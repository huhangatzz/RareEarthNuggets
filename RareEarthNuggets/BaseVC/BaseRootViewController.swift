//
//  BaseRootViewController.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/27.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import Moya

import RswiftResources
import SVProgressHUD

class BaseRootViewController: UIViewController {
    
    // 监听点击错误
    let errorRetry = PublishSubject<Void>()
    
    // 网络错误视图
    fileprivate lazy var networkErrorPresenter = NetworkErrorPresenter(containerView: view, retryObserver: errorRetry.asObserver())

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .defaultBackgroundColor
        
        // 添加返回按钮
        let backItem = UIBarButtonItem(image: R.image.back(), style: .plain, target: self, action: #selector(leftBackItemAction(_:)))
        navigationItem.leftBarButtonItem = (navigationController?.viewControllers.count ?? 0) > 1 ? backItem : nil
        navigationItem.hidesBackButton = true
        
        // 深浅模式变化时更新 SVProgressHUD 样式
        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (_: BaseRootViewController, _: UITraitCollection) in
            SVProgressHUD.styleSetting()
        }
    }
    
    // 点击返回按钮
    @objc func leftBackItemAction(_ item: UIBarButtonItem) {
        navigationController?.popViewController(animated: true)
    }
    
    // 控制器是否销毁
    deinit {
        deinitDDLog()
    }
}

// 绑定错误视图 UI
extension Reactive where Base: BaseRootViewController {
    var networkError: Binder<MoyaError?> {
        return Binder(base) { vc, error in
            vc.networkErrorPresenter.setVisible(error != nil)
        }
    }
}
