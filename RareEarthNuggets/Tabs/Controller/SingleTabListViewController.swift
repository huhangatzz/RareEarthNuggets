//
//  SingleTabListViewController.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/31.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import Moya
import MJRefresh

class SingleTabListViewController: BaseTableRootViewController {
    override var registeredCellTypes: [UITableViewCell.Type] { [UITableViewCell.self, HomeInfoCell.self] }
    
    private let type: TagType
    private let tabModel: TabModel
    private let cellSelected: ((InfoModel) -> Void)?
    private var hasRequestedData = false
    private lazy var viewModel = SingleTabViewModel(type: type, tabId: tabModel.id ?? 0)
    
    init(type: TagType, tabModel: TabModel, cellSelected: ((InfoModel) -> Void)?) {
        self.type = type
        self.tabModel = tabModel
        self.cellSelected = cellSelected
        super.init(nibName: nil, bundle: nil)
    }
    
    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configUI()
        binding()
        requestData()
    }
    
    // 由父控制器在该页第一次显示时调用
    func requestData() {
        guard !hasRequestedData else { return }
        hasRequestedData = true
        viewModel.inputs.loadData(actionType: .refresh)
    }
}

private extension SingleTabListViewController {
    private func configUI() {
        title = tabModel.name
    }
    
    func binding() {
        
        /* -------------- 通用方法 -------------- */
        // 下拉刷新
        tableView.mj_header?.rx.refresh
            .map { ScrollActionType.refresh }
            .bind(onNext: viewModel.inputs.loadData)
            .disposed(by: rx.disposeBag)
        
        // 上拉加载
        tableView.mj_footer?.rx.refresh
            .map { ScrollActionType.loadMore }
            .bind(onNext: viewModel.inputs.loadData)
            .disposed(by: rx.disposeBag)
        
        // 网络错误
        viewModel.outputs.networkError
            .bind(to: self.rx.networkError)
            .disposed(by: rx.disposeBag)
        
        // 点击错误视图重试
        errorRetry
            .map { ScrollActionType.refresh }
            .bind(onNext: viewModel.inputs.loadData)
            .disposed(by: rx.disposeBag)
        
        // 刷新控件状态
        viewModel.outputs.refreshSubject
            .bind(to: tableView.rx.refreshAction)
            .disposed(by: rx.disposeBag)
        
        // 数据为空
        viewModel.outputs.dataSource
            .map { $0.isEmpty }
            .bind(to: self.isEmptyRelay)
            .disposed(by: rx.disposeBag)
        
        
        /* -------------- 数据展示和点击 -------------- */
        viewModel.outputs.dataSource
            .asDriver(onErrorJustReturn: [])
            .drive(tableView.rx.items) { (tableView, _, info) in
                guard let cell = tableView.dequeueReusableCell(withIdentifier: HomeInfoCell.className) as? HomeInfoCell else { return UITableViewCell() }
                cell.info = info
                return cell
            }
            .disposed(by: rx.disposeBag)
        
        tableView.rx.modelSelected(InfoModel.self)
            .bind { [weak self] info in
                self?.cellSelected?(info)
            }
            .disposed(by: rx.disposeBag)
    }
}
