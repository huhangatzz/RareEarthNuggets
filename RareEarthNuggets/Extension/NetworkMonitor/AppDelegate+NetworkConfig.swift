//
//  AppDelegate+NetworkConfig.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import Foundation
import RxSwift
import NSObject_Rx

extension AppDelegate {
    func createUpNetworkMonitoring() {
        createUpNativeNetworkMonitor()
    }
    
    private func createUpNativeNetworkMonitor() {
        NetworkMonitor.shared.statusObservable
            .distinctUntilChanged()
            .subscribe { status in
                NSLogDebug("Rx网络监听: isConnected=\(status.isConnected), interface=\(status.interface)")
            }
            .disposed(by: rx.disposeBag)
    }
}
