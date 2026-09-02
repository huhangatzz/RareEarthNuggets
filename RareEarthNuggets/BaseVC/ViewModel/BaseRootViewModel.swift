//
//  BaseRootViewModel.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/27.
//

import Foundation
import RxSwift
import RxRelay
import NSObject_Rx
import Moya

class BaseRootViewModel: HasDisposeBag, TypeNameProtocol {
    
    // 输入输出
    var inputs: Self { self }
    var outputs: Self { self }
    
    // 网络请求错误流
    let networkError = PublishSubject<MoyaError?>()
    
    // 加载状态流
    let isLoading = BehaviorRelay(value: false)
    
    // 输入调试日志
    deinit {
        NSLogDebug("⚠️\(classNameWithoutNamespace)被销毁了")
    }
}

// 提取 Moya 错误
extension SingleEvent {
    // 如果是 Moya 错误返回错误对象，否则返回nil
    var moyaError: MoyaError? {
        switch self {
        case .success:
            return nil
        case .failure(let error):
            guard let moyaError = error as? MoyaError else { return nil }
            return moyaError
        }
    }
}
