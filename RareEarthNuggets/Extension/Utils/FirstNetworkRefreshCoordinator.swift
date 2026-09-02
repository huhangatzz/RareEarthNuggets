//
//  FirstNetworkRefreshCoordinator.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import UIKit
import RxCocoa
import RxSwift

final class FirstNetworkRefreshCoordinator {
    
    private weak var tabBarController: UITabBarController?
    private let userDefaults: UserDefaults
    private let completionKey: String
    private let disposeBag = DisposeBag()
    
    init(tabBarController: UITabBarController,
         userDefaults: UserDefaults = .standard,
         completionKey: String = kIsFirst) {
        self.tabBarController = tabBarController
        self.userDefaults = userDefaults
        self.completionKey = completionKey
    }
    
    func startFirstNetworkRefresh() {
        guard userDefaults.object(forKey: completionKey) == nil else { return }

        let networkBecameAvailable = NetworkMonitor.shared.isConnectedObservable
            .skip(1)
            .filter { $0 }

        let appBecameActiveWithNetwork = NotificationCenter.default.rx
            .notification(UIApplication.didBecomeActiveNotification)
            .skip(1)
            .withLatestFrom(NetworkMonitor.shared.isConnectedObservable)
            .filter { $0 }

        Observable.merge(networkBecameAvailable, appBecameActiveWithNetwork)
            .take(1)
            .subscribe(onNext: { [weak self] _ in
                guard let self, refreshSelectedContentController() else { return }
                userDefaults.set(true, forKey: completionKey)
            })
            .disposed(by: disposeBag)
    }

    @discardableResult
    private func refreshSelectedContentController() -> Bool {
        let selectedController = tabBarController?.selectedViewController
        let contentController = (selectedController as? UINavigationController)?.topViewController
            ?? selectedController

        guard let refreshableController = contentController as? TabBarVCChildrenRefreshProtocol else {
            return false
        }

        refreshableController.dataRefresh()
        return true
    }
}
