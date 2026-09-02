//
//  NetworkMonitor.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import Foundation
import Network
import RxSwift
import RxRelay

enum NetworkInterfaceType: String, Equatable {
    case wifi
    case cellular
    case wiredEthernet
    case loopback
    case other
    case unknown

    init(_ type: NWInterface.InterfaceType?) {
        switch type {
        case .wifi:
            self = .wifi
        case .cellular:
            self = .cellular
        case .wiredEthernet:
            self = .wiredEthernet
        case .loopback:
            self = .loopback
        case .other:
            self = .other
        case nil:
            self = .unknown
        @unknown default:
            self = .other
        }
    }
}

struct NetworkStatus: Equatable {
    let isConnected: Bool
    let interface: NetworkInterfaceType
}

final class NetworkMonitor {
    static let shared = NetworkMonitor()

    var statusObservable: Observable<NetworkStatus> {
        statusRelay.asObservable()
    }
    
    //Rx 简化流，只输出布尔；distinctUntilChanged()：相同值不会重复下发事件，减少回调刷屏。
    public var isConnectedObservable: Observable<Bool> {
        statusRelay
            .map { $0.isConnected }
            .distinctUntilChanged()
    }

    private let monitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "com.rareearthnuggets.network.monitor")
    private let statusRelay = BehaviorRelay(
        value: NetworkStatus(isConnected: false, interface: .unknown)
    )

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let status = NetworkStatus(
                isConnected: path.status == .satisfied,
                interface: NetworkInterfaceType(path.activeInterfaceType)
            )

            DispatchQueue.main.async {
                self?.statusRelay.accept(status)
            }
        }
        monitor.start(queue: monitorQueue)
    }

    deinit {
        monitor.cancel()
    }
}

private extension NWPath {
    var activeInterfaceType: NWInterface.InterfaceType? {
        let interfaceTypes: [NWInterface.InterfaceType] = [
            .wifi,
            .cellular,
            .wiredEthernet,
            .loopback,
            .other
        ]
        return interfaceTypes.first(where: usesInterfaceType)
    }
}
