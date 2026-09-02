//
//  MyAppThemeController.swift
//  RxResearch
//
//  Created by huhang on 2025/8/25.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import MJRefresh

final class MyAppThemeController: BaseTableRootViewController {

    private let themeTypes = ThemeType.allCases

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindThemeTypes()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }
}

private extension MyAppThemeController {
    func setupUI() {
        title = "主题切换"
        tableView.mj_header = nil
        tableView.mj_footer = nil
        tableView.emptyDataSetSource = nil
        tableView.emptyDataSetDelegate = nil
        tableView.rowHeight = 44
    }

    func bindThemeTypes() {
        Driver.just(themeTypes)
            .drive(tableView.rx.items) { tableView, _, type in
                let identifier = UITableViewCell.className
                let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
                    ?? UITableViewCell(style: .default, reuseIdentifier: identifier)
                cell.textLabel?.text = type.title
                cell.accessoryType = type == ThemeType.current ? .checkmark : .none
                return cell
            }
            .disposed(by: rx.disposeBag)

        tableView.rx.modelSelected(ThemeType.self)
            .bind { [weak self] type in
                guard type != ThemeType.current else { return }
                ThemeType.apply(type)
                self?.tableView.reloadData()
                Haptics.success.feedback()
            }
            .disposed(by: rx.disposeBag)
    }

}
