//
//  AppIconSelectController.swift
//  RxResearch
//
//  Created by huhang on 2025/8/24.
//

import UIKit

import RxSwift
import RxCocoa
import NSObject_Rx
import MJRefresh

final class AppIconSelectController: BaseTableRootViewController {

    private let iconTypes = AppIconType.allCases
    private var isChangingIcon = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        binding()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }
}

extension AppIconSelectController {
    private func setupUI() {
        title = "更换App图标"
        tableView.mj_header = nil
        tableView.mj_footer = nil
        tableView.emptyDataSetSource = nil
        tableView.emptyDataSetDelegate = nil
        tableView.rowHeight = 44
        tableView.tableFooterView = UIView()
    }
    
    private func binding() {
        Driver.just(iconTypes)
            .drive(tableView.rx.items) { (tableView, _, type) in
                let cell = tableView.dequeueReusableCell(withIdentifier: UITableViewCell.className)!
                cell.textLabel?.text = type.title
                cell.accessoryType = type.isSelected(
                    alternateIconName: UIApplication.shared.alternateIconName
                ) ? .checkmark : .none
                return cell
            }
            .disposed(by: rx.disposeBag)
        
        tableView.rx.modelSelected(AppIconType.self)
            .bind { [weak self] type in
                self?.changeIcon(to: type)
            }
            .disposed(by: rx.disposeBag)
    }

    private func changeIcon(to type: AppIconType) {
        guard UIApplication.shared.supportsAlternateIcons else {
            Toast.error("当前设备不支持更换 App 图标")
            return
        }

        guard !isChangingIcon else { return }

        guard !type.isSelected(alternateIconName: UIApplication.shared.alternateIconName) else {
            Toast.warning("当前正在使用该图标")
            return
        }

        isChangingIcon = true
        tableView.isUserInteractionEnabled = false

        UIApplication.shared.setAlternateIconName(type.iconName) { [weak self] error in
            DispatchQueue.main.async {
                self?.handleIconChangeResult(error)
            }
        }
    }

    private func handleIconChangeResult(_ error: Error?) {
        isChangingIcon = false
        tableView.isUserInteractionEnabled = true
        tableView.reloadData()

        if let error {
            debugLog("设置 App Icon 失败：\(error)")
            Toast.error("图标更换失败，请稍后重试")
        } else {
            Toast.success("图标更换成功")
        }
    }
}
