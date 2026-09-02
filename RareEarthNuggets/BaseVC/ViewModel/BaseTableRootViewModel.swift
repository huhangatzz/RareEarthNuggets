//
//  BaseTableRootViewModel.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/27.
//

import Foundation
import RxSwift
import RxCocoa
import NSObject_Rx

class BaseTableRootViewModel: BaseRootViewModel, VMPageSetting {
    //VMPageBaseSetting协议属性
    var pageNum: Int
    
    //VMPageSetting协议属性
    let refreshSubject = PublishSubject<MJRefreshAction>()
    
    init(pageNum: Int = 1) {
        self.pageNum = pageNum
        super.init()
    }
}

// VMPageBaseSetting协议方法
extension BaseTableRootViewModel {
    func resetPageNumAndFooterType() {
        pageNum = 0
        refreshSubject.onNext(.resetNoMoreData)
    }
    
    func loadMoreFailureResetPageNum() {
        pageNum = max(0, pageNum-1)
    }
}

// 额外增加的方法
extension BaseTableRootViewModel {
    // 完成刷新状态
    func finishRefreshed(_ actionType: ScrollActionType) {
        switch actionType {
        case .refresh:
            refreshSubject.onNext(.stopRefresh)
        case .loadMore:
            refreshSubject.onNext(.stopLoadMore)
        }
    }
}
