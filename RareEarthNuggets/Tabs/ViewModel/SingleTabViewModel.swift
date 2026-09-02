//
//  SingleTabViewModel.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/31.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import Moya

class SingleTabViewModel: BaseTableRootViewModel, VMOutputs {
    private let type: TagType
    private let tabId: Int
    
    // VMOutputs协议属性
    let dataSource = BehaviorRelay<[InfoModel]>(value: [])
    
    // 初始化方法
    init(type: TagType, tabId: Int) {
        self.type = type
        self.tabId = tabId
        super.init(pageNum: type.pageNum)
    }
}

// VMInputs协议
extension SingleTabViewModel: VMInputs {
    func loadData(actionType: ScrollActionType) {
        switch actionType {
        case .refresh:
            pageNum = type.pageNum
            refreshSubject.onNext(.resetNoMoreData)
        case .loadMore:
            pageNum += 1
        }
        requestData(page: pageNum, actionType: actionType)
    }
}

// 请求网络数据
private extension SingleTabViewModel {
    func requestData(page:Int, actionType: ScrollActionType) {
        
        // 是否有缓存数据
        let hasCacheData = (actionType == .refresh && loadCachedDataIfNeeded(page: page))
        
        // 请求数据
        tabsProvider.rx.request(.articles(type: type, tabID: tabId, page: page, showLoading: (actionType == .refresh && !hasCacheData)))
            .map(BaseModel<PageList<InfoModel>>.self)
            .subscribe { [weak self] event in
                guard let self else { return }
                
                // 结束刷新
                finishRefreshed(actionType)
                
                switch event {
                case .success(let response):
                    let pageModel = response.data
                    let items = pageModel?.datas ?? []
                    
                    // 更新数据
                    if actionType == .refresh {
                        dataSource.accept(items)
                    } else {
                        dataSource.accept(dataSource.value+items)
                    }
                    
                    // 判断是否见底了
                    if pageModel?.isNoMoreData == true, !dataSource.value.isEmpty {
                        refreshSubject.onNext(.showNoMoreData)
                    }
                    
                    // 没有网络错误
                    networkError.onNext(nil)
                case .failure(let error):
                    // 回退页数
                    if actionType == .loadMore {
                        pageNum = max(type.pageNum, page-1)
                    }
                    
                    // 发送错误
                    if dataSource.value.isEmpty, let moyaError = error as? MoyaError {
                        networkError.onNext(moyaError)
                    }
                }
            }
            .disposed(by: disposeBag)
    }
}

// 是否有缓存
extension SingleTabViewModel {
    @discardableResult
    func loadCachedDataIfNeeded(page: Int) -> Bool {
        guard dataSource.value.isEmpty else { return true }
        
        let target = TabsService.articles(type: type, tabID: tabId, page: page, showLoading: false)
        guard let response = responseCachePlugin.cachedResponse(for: target),
              let model = try? response.map(BaseModel<PageList<InfoModel>>.self),
              let items = model.data?.datas,
              !items.isEmpty else { return false }
        
        dataSource.accept(items)
        return true
    }
}
