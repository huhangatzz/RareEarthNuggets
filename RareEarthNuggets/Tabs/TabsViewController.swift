//
//  TabsViewController.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import SnapKit

class TabsViewController: BaseRootViewController {
    private let type: TagType
    private let segmentView = SegmentedPageView()
    private lazy var viewModel = TabsViewModel(type: type)
    
    init(type: TagType) {
        self.type = type
        super.init(nibName: nil, bundle: nil)
    }
    
    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configUI()
        binding()
        viewModel.inputs.loadData()
    }
}

extension TabsViewController {
    func configUI() {
        title = type.title
        
        // 分段视图
        view.addSubview(segmentView)
        segmentView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
        }
    }
    
    func binding() {
        // 监听网络错误
        viewModel.outputs.networkError
            .bind(to: self.rx.networkError)
            .disposed(by: rx.disposeBag)
        
        // 监听点击错误视图
        self.errorRetry
            .bind { [weak self] in
                self?.viewModel.loadData()
            }
            .disposed(by: rx.disposeBag)
        
        // 监听数据
        viewModel.outputs.dataSource
            .asDriver()
            .drive { [weak self] tabs in
                self?.updatePages(with: tabs)
            }
            .disposed(by: rx.disposeBag)
    }
    
    // 更新数据
    func updatePages(with tabs: [TabModel]) {
        segmentView.reload(
            titles: tabs.map({ $0.name ?? "" }),
            parentViewController: self,
            makeViewController: { [weak self] index in
                guard let self, tabs.indices.contains(index) else { return nil }
                return SingleTabListViewController(type: type, tabModel: tabs[index]) { infoModel in
                    self.pushToWebViewController(urlString: infoModel.link, title: infoModel.title)
                }
            },
            didDisplay: { controller in
                (controller as? SingleTabListViewController)?.requestData()
            }
        )
    }
}

// app第一次安装时获取网络权限后刷新数据
extension TabsViewController : TabBarVCChildrenRefreshProtocol {
    func dataRefresh() {
        viewModel.inputs.loadData()
    }
}
