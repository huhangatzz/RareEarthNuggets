//
//  ViewModelProtocol.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/27.
//

import Foundation
import RxSwift
import RxCocoa

// 上下刷新行为类型
enum ScrollActionType {
    case refresh
    case loadMore
}

// vm输入行为
protocol VMInputs {
    func loadData(actionType: ScrollActionType)
}

// vm输出行为
protocol VMOutputs {
    associatedtype T
    var dataSource: BehaviorRelay<T> { get }
}

// 包含分页的VMPage设置
protocol VMPageSetting: VMPageBaseSetting {
    var refreshSubject: PublishSubject<MJRefreshAction> { get }
}

protocol VMPageBaseSetting {
    // 页面数
    var pageNum: Int { get set }
    
    //重置页码数和刷新状态
    func resetPageNumAndFooterType()
    
    //加载更多失败回退页码数
    func loadMoreFailureResetPageNum()
}
