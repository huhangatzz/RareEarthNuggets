//
//  AppDelegate.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import UIKit
import CocoaLumberjack

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    var applicationFileLogger: DDFileLogger?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
       
        //日志
        configureLogging()
        //网络状态监听
        createUpNetworkMonitoring()
        //基础配置
        setupAppConfiguration()
 
        return true
    }
}

extension AppDelegate {
    // MARK: UISceneSession Lifecycle
    /// 创建新的Scene会话时调用，返回Scene配置
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // name: 对应 Info.plist 里的 Scene 配置名称
        // sessionRole：区分是主窗口、外接屏幕等角色
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    /// 系统丢弃掉不再使用的Scene会话（比如后台杀掉窗口）
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // 这里可以做清理：移除对应scene的缓存数据、释放资源
    }
}
