//
//  ObserverType+Extension.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import RxSwift

extension ObserverType where Element == Void {
    //传递空数据流
    public func onNext() {
        on(.next(()))
    }
}
