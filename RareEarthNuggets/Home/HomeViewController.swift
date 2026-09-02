//
//  HomeViewController.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import Moya
import MJRefresh

class HomeViewController: BaseTableRootViewController {

    // 注册cell
    override var registeredCellTypes: [UITableViewCell.Type] { [UITableViewCell.self, HomeInfoCell.self] }
    
    // 创建viewModel
    private let viewModel = HomeViewModel()
    
    //轮播图
    private lazy var bannerView: HomeBannerView = {
        let bannerView = HomeBannerView(frame: .zero)
        bannerView.onSelectBanner = { [weak self] banner in
            self?.pushToWebViewController(urlString: banner.link, title: banner.title)
        }
        return bannerView
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configUI()
        binding()
        viewModel.inputs.loadData(actionType: .refresh)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 屏幕旋转会执行
        updateBannerFrameIfNeeded()
    }
}

extension HomeViewController {
    private func configUI() {
        tableView.estimatedRowHeight = 88
        tableView.tableHeaderView = bannerView
    }

    private func updateBannerFrameIfNeeded() {
        let width = tableView.bounds.width
        guard width > 0 else { return }
        let targetSize = CGSize(width: width, height: width * 9.0 / 16.0)
        guard bannerView.frame.size != targetSize else { return }
        bannerView.frame = CGRect(origin: .zero, size: targetSize)
        tableView.tableHeaderView = bannerView
    }
    
    private func binding() {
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
        
        // 点击cell
        tableView.rx.modelSelected(InfoModel.self)
            .bind { [weak self] model in
                self?.pushToWebViewController(urlString: model.link, title: model.title)
            }
            .disposed(by: rx.disposeBag)
        
        // 轮播图数据绑定
        viewModel.outputs.banners
            .bind(to: bannerView.rx.banners)
            .disposed(by: rx.disposeBag)
    }
}

// app第一次安装时获取网络权限后刷新数据
extension HomeViewController : TabBarVCChildrenRefreshProtocol {
    func dataRefresh() {
        viewModel.inputs.loadData(actionType: .refresh)
    }
}
