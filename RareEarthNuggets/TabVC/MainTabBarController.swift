//
//  MainTabBarController.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import UIKit

class MainTabBarController: UITabBarController {

    private let tabConfig = MainTabBarType.allTabs
    private lazy var refreshCoordinator = FirstNetworkRefreshCoordinator(tabBarController: self)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .defaultBackgroundColor
        configureTabBarAppearance()
        addChildControllers()
        
        // 第一次安装app时,获取网络权限后刷新数据
        refreshCoordinator.startFirstNetworkRefresh()
    }
 
    // MARK: - 添加所有子控制器
    private func addChildControllers() {
        let controllers = tabConfig.map(addOnlyChileController)
        setViewControllers(controllers, animated: false)
    }
    
    // MARK: - 添加子控制器
    private func addOnlyChileController(tab: MainTabBarType) -> UIViewController {
        let subVC = tab.createViewController()
        subVC.tabBarItem.title = tab.title
        subVC.tabBarItem.image = UIImage(named: tab.defaultImgName)
        subVC.tabBarItem.selectedImage = UIImage(named: tab.selectImgName)
        subVC.title = tab.title
        let rootNC = BaseRootNavigationController(rootViewController: subVC)
        return rootNC
    }
    
    //无论页面是否滚动，tabbar 背景颜色始终保持纯色不透明，不会出现滑动就变透明的现象
    private func configureTabBarAppearance() {
        guard #available(iOS 13.0, *) else { return }

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .defaultBackgroundColor
        tabBar.standardAppearance = appearance
        
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
    }
}
