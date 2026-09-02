//
//  My.swift
//  RxResearch
//
//  Created by huhang on 2025/8/21.
//

import UIKit

/// “我的”页面菜单配置。菜单项采用数据驱动方式声明。
struct My: Equatable {
    enum Visibility: Equatable {
        case always
        case loggedIn
        case loggedOut

        func isVisible(isLoggedIn: Bool) -> Bool {
            switch self {
            case .always: return true
            case .loggedIn: return isLoggedIn
            case .loggedOut: return !isLoggedIn
            }
        }
    }

    enum CellKind: Equatable {
        case standard
        case message
        case logout
    }

    enum Action: Equatable {
        case route(className: String)
        case safari(urlString: String)
        case logout
    }

    let title: String
    let cellKind: CellKind
    let action: Action
    let accessoryType: UITableViewCell.AccessoryType
    private let visibility: Visibility

    private init(
        title: String,
        cellKind: CellKind = .standard,
        action: Action,
        accessoryType: UITableViewCell.AccessoryType = .disclosureIndicator,
        visibility: Visibility = .always
    ) {
        self.title = title
        self.cellKind = cellKind
        self.action = action
        self.accessoryType = accessoryType
        self.visibility = visibility
    }
    
    private static func route(
        _ title: String,
        to className: String,
        cellKind: CellKind = .standard,
        visibility: Visibility = .always
    ) -> My {
        My(
            title: title,
            cellKind: cellKind,
            action: .route(className: className),
            visibility: visibility
        )
    }
}

extension My {
    private static let myGitHub = My(title: "作者的GitHub", action: .safari(urlString: "https://github.com/huhangatzz"))
    private static let appIcon = route("更换App图标", to: "AppIconSelectController")
    private static let treeCellStyleChange = route("更换体系Cell布局", to: "TreeCellStyleChangeController")
    private static let myCollect = route("我的收藏", to: "MyCollectionController", visibility: .loggedIn)
    private static let theme = route("主题切换", to: "MyAppThemeController")
    
    //登录时展示
    private static let myMessage = route("我的站内消息", to: "MyMessageController", cellKind: .message, visibility: .loggedIn)
    private static let logout = My(title: "登出", cellKind: .logout, action: .logout, accessoryType: .none, visibility: .loggedIn)
    
    //未登录时展示
    private static let login = route("登录", to: "LoginViewController", visibility: .loggedOut)
    
    /// 唯一的菜单配置入口；菜单增删和排序只需修改这里。
    private static let allItems: [My] = [
        myGitHub, appIcon, treeCellStyleChange,theme, myCollect, myMessage, login, logout
    ]

    static func dataSource(isLoggedIn: Bool) -> [My] {
        allItems.filter { $0.visibility.isVisible(isLoggedIn: isLoggedIn) }
    }
}
