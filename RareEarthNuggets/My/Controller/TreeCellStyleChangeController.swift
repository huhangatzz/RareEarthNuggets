//
//  TreeCellStyleChangeController.swift
//  RxResearch
//
//  Created by huhang on 2025/8/24.
//

import UIKit

import RxSwift
import RxCocoa
import NSObject_Rx
import MJRefresh

class TreeCellStyleChangeController: BaseTableRootViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        binding()
    }
}

extension TreeCellStyleChangeController {
    private func setupUI() {
        title = "更换App图标"
        tableView.mj_header = nil
        tableView.mj_footer = nil
        tableView.emptyDataSetSource = nil
        tableView.emptyDataSetDelegate = nil
        tableView.rowHeight = 44
    }
    
    private func binding() {
        Driver.just(LayoutType.allCases)
            .drive(tableView.rx.items) { (tableView, _, type) in
                let cell = tableView.dequeueReusableCell(withIdentifier: UITableViewCell.className)!
                cell.textLabel?.text = type.title
                return cell
            }
            .disposed(by: rx.disposeBag)
        
        tableView.rx.itemSelected
            .bind { [weak self] indexPath in
                self?.tableView.deselectRow(at:indexPath, animated: false)
                let type = LayoutType.allCases[indexPath.row]
                AccountManager.shared.layoutType = type
                NotificationCenter.default.post(name: .Layout.typeChange, object: nil)
                Toast.show("\(type.title)切换成功")
            }
            .disposed(by: rx.disposeBag)
    }
}
