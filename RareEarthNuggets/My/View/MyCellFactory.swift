//
//  MyCellFactory.swift
//  RxResearch
//

import UIKit
import RxSwift

/// 负责“我的”列表 Cell 的创建与配置，让控制器只处理数据流和页面事件。
final class MyCellFactory {

    private let unreadMessageCount: Observable<Int>

    init(unreadMessageCount: Observable<Int>) {
        self.unreadMessageCount = unreadMessageCount
    }

    func makeCell(for item: My, in tableView: UITableView) -> UITableViewCell {
        let cell: UITableViewCell

        switch item.cellKind {
        case .logout:
            cell = (tableView.dequeueReusableCell(withIdentifier: LogoutCell.className) as? LogoutCell)
            ?? LogoutCell(style: .default, reuseIdentifier: LogoutCell.className)
        case .message:
            let messageCell = (tableView.dequeueReusableCell(withIdentifier: MessageCell.className) as? MessageCell)
            ?? MessageCell(style: .default, reuseIdentifier: MessageCell.className)
            messageCell.bindCount(to: unreadMessageCount)
            cell = messageCell
        case .standard:
            cell = tableView.dequeueReusableCell(withIdentifier: UITableViewCell.className)
                ?? UITableViewCell(style: .default, reuseIdentifier: UITableViewCell.className)
        }

        cell.textLabel?.text = item.title
        cell.accessoryType = item.accessoryType
        return cell
    }
}
