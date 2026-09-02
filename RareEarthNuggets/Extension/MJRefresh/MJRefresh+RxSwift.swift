//
//  MJRefresh+RxSwift.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import UIKit
import RxSwift
import RxCocoa
import MJRefresh

extension Reactive where Base: MJRefreshComponent {
    /// 刷新事件。
    ///
    /// MJRefresh 的 `state` 是 Objective-C KVO 属性，Swift typed KVO 在部分版本中
    /// 不会稳定收到状态变化。直接使用组件公开的 refreshingBlock，既避免手工 KVO，
    /// 也能确保用户下拉和 beginRefreshing 都会触发一次事件。
    var refresh: ControlEvent<Void> {
        let source = Observable<Void>.create { [weak component = base] observer in
            MainScheduler.ensureExecutingOnScheduler()
            guard let component else {
                observer.onCompleted()
                return Disposables.create()
            }

            component.refreshingBlock = {
                observer.onNext(())
            }

            return Disposables.create { [weak component] in
                component?.refreshingBlock = nil
            }
        }
        .take(until: deallocated)

        return ControlEvent(events: source)
    }
    
    //刷新状态
    var state: ControlProperty<MJRefreshState> {
        let source: Observable<MJRefreshState> = Observable.create { [weak component = base] observer in
            MainScheduler.ensureExecutingOnScheduler()
            guard let component else {
                observer.on(.completed)
                return Disposables.create()
            }
            let observation = component.observe(\.state, options: [.initial, .new]) { _, change in
                guard let state = change.newValue else { return }
                observer.onNext(state)
            }
            return Disposables.create {
                observation.invalidate()
            }
        }.take(until: deallocated)
        
        let bindingObserver = Binder<MJRefreshState>(base) { (component, state) in
            component.state = state
        }
        return ControlProperty(values: source, valueSink: bindingObserver)
    }
}
