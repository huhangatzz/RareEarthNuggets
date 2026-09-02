//
//  ExBehaviorRelay.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import RxRelay
import RxSwift

public final class ExBehaviorRelay<Element> {
    
    // 数据流,包装 Observable，不能发送 error、completed，只能发送 next 事件
    private let relay: BehaviorRelay<Element>
    
    // 是否忽略订阅瞬间当前值
    public let isIgnoreInitValue: Bool
    
    // 是否忽略绑定后第一次写入的值
    private var isIgnoreFirstAccept: Bool
    
    // 修改asObservable这个方法
    private var exObservable: Observable<Element> {
        let source = relay.asObservable()
        return isIgnoreInitValue ? source.skip(1) : source
    }
    
    // 初始化方法
    public init(value: Element,
                isIgnoreInitValue: Bool = false,
                isIgnoreFirstAccept: Bool = false) {
        self.relay = BehaviorRelay(value: value)
        self.isIgnoreInitValue = isIgnoreInitValue
        self.isIgnoreFirstAccept = isIgnoreFirstAccept
    }
    
    public func accept(_ event: Element) {
        if isIgnoreFirstAccept {
            isIgnoreFirstAccept = false
            return
        }
        relay.accept(event)
    }
    
    public var value: Element {
        relay.value
    }
}

extension ExBehaviorRelay: ObservableType {
    // ObservableType协议方法
    public func subscribe<Observer>(_ observer: Observer) -> Disposable where Observer : ObserverType, Element == Observer.Element {
        exObservable.subscribe(observer)
    }
    
    // ObservableConvertibleType协议方法
    public func asObservable() -> Observable<Element> {
        exObservable
    }
}

extension ObservableType {
    
    public func bind(to relays: ExBehaviorRelay<Element>...) -> Disposable {
        self.bind(to: relays)
    }
    
    public func bind(to relays: ExBehaviorRelay<Element?>...) -> Disposable {
        self.map { $0 as Element? }
            .bind(to: relays)
    }
    
    private func bind(to relays: [ExBehaviorRelay<Element>]) -> Disposable {
        subscribe(onNext: { element in
            relays.forEach { $0.accept(element) }
        })
    }
}
