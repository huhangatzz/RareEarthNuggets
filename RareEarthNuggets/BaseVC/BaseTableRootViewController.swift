//
//  BaseTableRootViewController.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import MJRefresh
import SnapKit
import RswiftResources

class BaseTableRootViewController: BaseRootViewController, UITableViewDelegate {

    // 定义平铺tableView
    lazy var tableView = UITableView(frame: .zero, style: .plain)
    
    // 点击事件
    let emptyDataButtonTap = PublishSubject<Void>()
    
    // 首次网络结果返回前不展示空数据页
    let isEmptyRelay = ExBehaviorRelay(value: false,
                                       isIgnoreInitValue: true,
                                       isIgnoreFirstAccept: true)
    
    // 子类只注册自己实际使用的 Cell，避免基础控制器依赖具体业务模块。
    var registeredCellTypes: [UITableViewCell.Type] { [UITableViewCell.self] }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        createUpPlainTableView()
        baseTableRootBinding()
    }
}

extension BaseTableRootViewController {
    
    // 创建表格视图
    private func createUpPlainTableView() {
        tableView.tableFooterView = UIView()
        tableView.rx.setDelegate(self).disposed(by: rx.disposeBag)
        if #available(iOS 15, *) {
            tableView.sectionHeaderTopPadding = 0
        }
        
        // 设置EmptyDataSet的数据源和代理
        tableView.emptyDataSetSource = self
        tableView.emptyDataSetDelegate = self
        
        // 刷新
        tableView.mj_header = MJRefreshNormalHeader()
        
        let footer = MJRefreshAutoNormalFooter()
        footer.setTitle("上拉加载更多", for: .idle)
        footer.setTitle("正在加载更多...", for: .refreshing)
        footer.isRefreshingTitleHidden = false
        footer.triggerAutomaticallyRefreshPercent = -2
        // 首次请求结果返回前没有可加载的列表内容，Footer 默认隐藏。
        footer.isHidden = true
        tableView.mj_footer = footer
        
        // 布局表格视图
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 注册Cell之后,就可以直接在数据源中进行强制与复用,而不用再写if 与 else了
        registeredCellTypes.forEach {
            tableView.register($0, forCellReuseIdentifier: $0.className)
        }
    }
    
    // 绑定数据
    private func baseTableRootBinding() {
        tableView.rx.itemSelected
            .bind { [weak self] indexPath in
                self?.tableView.deselectRow(at:indexPath, animated: false)
            }
            .disposed(by: rx.disposeBag)
        
        // 数据为空
        isEmptyRelay
            .distinctUntilChanged()
            .bind { [weak self] noContent in
                guard let self else { return }
                
                tableView.mj_footer?.isHidden = noContent
                tableView.reloadEmptyDataSet()
            }
            .disposed(by: rx.disposeBag)
        
        // 点击空数据视图
        emptyDataButtonTap
            .bind { [weak self] _ in
                self?.tableView.mj_header?.beginRefreshing()
            }
            .disposed(by: rx.disposeBag)
    }
}

// 配置空数据占位图
// MARK: - EmptyDataSetSource
extension BaseTableRootViewController: EmptyDataSetSource {
    func image(forEmptyDataSet scrollView: UIScrollView) -> UIImage? {
        return R.image.icon_default_no_empty_img()
    }

    func description(forEmptyDataSet scrollView: UIScrollView) -> NSAttributedString? {
        return NSAttributedString(string: "尝试点击刷新获取数据")
    }

    func backgroundColor(forEmptyDataSet scrollView: UIScrollView) -> UIColor? {
        return .clear
    }

    func verticalOffset(forEmptyDataSet scrollView: UIScrollView) -> CGFloat {
        return -60
    }
}

// MARK: - EmptyDataSetDelegate
extension BaseTableRootViewController: EmptyDataSetDelegate {
    func emptyDataSetShouldDisplay(_ scrollView: UIScrollView) -> Bool {
        return isEmptyRelay.value
    }

    func emptyDataSetShouldAllowScroll(_ scrollView: UIScrollView) -> Bool {
        return true
    }
    
    func emptyDataSet(_ scrollView: UIScrollView, didTapView view: UIView) {
        emptyDataButtonTap.onNext()
    }
}
