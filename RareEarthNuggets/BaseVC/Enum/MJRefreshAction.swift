//
//  MJRefreshAction.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/27.
//

import UIKit
import RxSwift
import RxCocoa
import MJRefresh

/// 供ViewModel使用
enum MJRefreshAction {
    /// 开始刷新
    case begainRefresh
    /// 停止刷新
    case stopRefresh
    /// 开始加载更多
    case begainLoadMore
    /// 停止加载更多
    case stopLoadMore
    /// 显示无更多数据
    case showNoMoreData
    /// 重置无更多数据
    case resetNoMoreData
}

extension Reactive where Base: UIScrollView {
    var refreshAction: Binder<MJRefreshAction> {
        return Binder(base) { (target, action) in
            switch action {
            case .begainRefresh:
                if let header = target.mj_header {
                    header.beginRefreshing()
                }
            case .stopRefresh:
                if let header = target.mj_header {
                    header.endRefreshing()
                }
            case .begainLoadMore:
                if let footer = target.mj_footer {
                    footer.beginRefreshing()
                }
            case .stopLoadMore:
                if let footer = target.mj_footer {
                    footer.endRefreshing()
                }
            case .showNoMoreData:
                if let footer = target.mj_footer {
                    footer.endRefreshingWithNoMoreData()
                }
            case .resetNoMoreData:
                if let footer = target.mj_footer {
                    footer.resetNoMoreData()
                }
            }
        }
    }
}
