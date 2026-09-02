//
//  MainTabBarType.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import UIKit
import RswiftResources

@MainActor
struct MainTabBarType {
    let title: String
    let defaultImgName: String
    let selectImgName: String
    
    private let makeViewController: () -> UIViewController
    
    private init(title: String, defaultImgName: String, selectImgName: String, makeViewController: @escaping () -> UIViewController) {
        self.title = title
        self.defaultImgName = defaultImgName
        self.selectImgName = selectImgName
        self.makeViewController = makeViewController
    }
    
    func createViewController() -> UIViewController {
        makeViewController()
    }
}

extension MainTabBarType {
    static let allTabs: [MainTabBarType] = [
        MainTabBarType(title: "首页", defaultImgName: R.image.home.name, selectImgName: R.image.home_selected.name, makeViewController: { HomeViewController() }),
        
        MainTabBarType(title: "项目", defaultImgName: R.image.project.name, selectImgName: R.image.project_selected.name, makeViewController: { TabsViewController(type: .project) }),
        
        MainTabBarType(title: "公众号", defaultImgName: R.image.publicNumber.name, selectImgName: R.image.publicNumber_selected.name, makeViewController: { TabsViewController(type: .publicNumber) }),
        
        MainTabBarType(title: "体系", defaultImgName: R.image.tree.name, selectImgName: R.image.tree_selected.name, makeViewController: { TreeViewController(type: .tree) }),
        
        MainTabBarType(title: "我的", defaultImgName: R.image.my.name, selectImgName: R.image.my_selected.name, makeViewController: { MyViewController() })
    ]
}
