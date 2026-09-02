//
//  MyViewController.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import SafariServices
import SVProgressHUD
import MJRefresh

final class MyViewController: BaseTableRootViewController {
    override var registeredCellTypes: [UITableViewCell.Type] { [UITableViewCell.self, LogoutCell.self,MessageCell.self] }

    private let viewModel = MyViewModel()
    private let refreshHeader = MJRefreshNormalHeader()

    private lazy var cellFactory = MyCellFactory(
        unreadMessageCount: AccountManager.shared.myUnreadMessageCountRelay.asObservable()
    )

    private lazy var profileView = MyView(
        frame: CGRect(x: 0, y: 0, width: kScreenWidth, height: kScreenWidth_9_16)
    )
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        binding()
    }
}

extension MyViewController {
    private func setupUI() {
        tableView.mj_footer = nil
        tableView.emptyDataSetSource = nil
        tableView.emptyDataSetDelegate = nil
        tableView.rowHeight = 44
        tableView.tableHeaderView = profileView
        updateRefreshHeader(isLoggedIn: AccountManager.shared.isLoginRelay.value)
    }
    
    private func binding() {
        refreshHeader.rx.refresh
            .bind(onNext: viewModel.inputs.loadData)
            .disposed(by: rx.disposeBag)
        
        viewModel.outputs.refreshSubject
            .bind(to: tableView.rx.refreshAction)
            .disposed(by: rx.disposeBag)
        
        // 登录后允许刷新用户数据，退出登录时移除刷新控件。
        AccountManager.shared.isLoginRelay
            .distinctUntilChanged()
            .bind { [weak self] isLoggedIn in
                self?.updateRefreshHeader(isLoggedIn: isLoggedIn)
            }
            .disposed(by: rx.disposeBag)

        AccountManager.shared.myCoinRelay
            .bind(to: profileView.rx.myInfo)
            .disposed(by: rx.disposeBag)
        
        viewModel.outputs.currentDataSource
            .asDriver()
            .drive(tableView.rx.items) { [cellFactory] tableView, _, item in
                cellFactory.makeCell(for: item, in: tableView)
            }
            .disposed(by: rx.disposeBag)
        
        tableView.rx.itemSelected
            .bind { [weak self] indexPath in
                guard let self else { return }
                
                self.tableView.deselectRow(at: indexPath, animated: false)
                let items = self.viewModel.outputs.currentDataSource.value
                guard items.indices.contains(indexPath.row) else { return }
                let item = items[indexPath.row]
                self.handleSelection(item)
            }
            .disposed(by: rx.disposeBag)
    }

    private func updateRefreshHeader(isLoggedIn: Bool) {
        tableView.mj_header = isLoggedIn ? refreshHeader : nil
    }

    private func handleSelection(_ item: My) {
        switch item.action {
        case .logout:
            logoutAction()
        case .safari(let urlString):
            guard let url = URL(string: urlString) else {
                debugLog("Invalid URL: \(urlString)")
                return
            }
            let viewController = SFSafariViewController(url: url)
            viewController.dismissButtonStyle = .close
            present(viewController, animated: true)
        case .route(let className):
            openViewController(className: className)
        }
    }

    private func openViewController(className: String) {
        guard let viewController: UIViewController = creatInstance(className: className) else {
            debugLog("Unable to create view controller: \(className)")
            return
        }
        navigationController?.pushViewController(viewController, animated: true)
    }
}

extension MyViewController {
    private func logoutAction() {
        presentConfirmationAlert(message: "是否确定退出登录?", confirmStyle: .destructive) { [weak self] in
            self?.performLogout()
        }
    }

    private func performLogout() {
        Haptics.success.feedback()
        viewModel.inputs.logout()
            .asDriver(onErrorJustReturn: BaseModel(data: nil, errorCode: nil, errorMsg: nil))
            .drive { baseModel in
                guard baseModel.isSuccess else { return }
                AccountManager.shared.clearAccountInfo()
                SVProgressHUD.showText("退出登录成功")
            }
            .disposed(by: rx.disposeBag)
    }
}

// MARK: - InnerEventResponsible
extension MyViewController: InnerEventResponsible {
    func innerEventHandle(event: any InnerEventConvertible) {
        guard let type = event as? InnerViewEvent else { return }
        switch type {
        case .custom(let dictionary):
            print(dictionary)
        }
    }
}

// MARK: - TabBarVCChildrenRefreshProtocol
extension MyViewController: TabBarVCChildrenRefreshProtocol {
    func dataRefresh() {
        debugLog("\(className) dataRefresh")
        viewModel.inputs.loadData()
    }
}
