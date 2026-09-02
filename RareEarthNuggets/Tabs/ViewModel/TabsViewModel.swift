//
//  TabsViewModel.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/31.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import Moya

typealias TreeViewModel = TabsViewModel

//这个类是获取分段数据,不使用刷新逻辑
class TabsViewModel: BaseTableRootViewModel {
    private let type: TagType
    
    // 输出
    let dataSource = BehaviorRelay<[TabModel]>(value: [])
    
    //初始化
    init(type: TagType) {
        self.type = type
        super.init()
    }
    
    // 输入
    func loadData() {
        
        // 是否有缓存值
        let hasCacheData = loadCacheDataIfNeeded()
        
        //请求分段数据
        tabsProvider.rx.request(.tags(type, showLoading: !hasCacheData))
            .map(BaseModel<[TabModel]>.self)
            .subscribe { [weak self] event in
                guard let self else { return }
                
                // 体系使用
                self.refreshSubject.onNext(.stopRefresh)
                
                switch event {
                case .success(let response):
                    dataSource.accept(response.data ?? [])
                    networkError.onNext(nil)
                case .failure(let error):
                    if dataSource.value.isEmpty,
                       let moyaError = error as? MoyaError {
                            networkError.onNext(moyaError)
                        }
                    }
                }
            .disposed(by: disposeBag)
    }
}

// 是否有缓存
private extension TabsViewModel {
    @discardableResult
    func loadCacheDataIfNeeded() -> Bool {
        guard dataSource.value.isEmpty else { return true }
        
        // 获取缓存
        let target = TabsService.tags(type, showLoading: false)
        guard let response = responseCachePlugin.cachedResponse(for: target),
              let model = try? response.map(BaseModel<[TabModel]>.self),
              let items = model.data,
              !items.isEmpty else {
            return false
        }
        
        dataSource.accept(items)
        return true
    }
}
