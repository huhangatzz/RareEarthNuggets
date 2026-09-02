//
//  SceneDelegate.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import UIKit
import SVProgressHUD

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        let window = UIWindow(windowScene: windowScene)
        window.backgroundColor = .defaultBackgroundColor
        window.makeKeyAndVisible()
        self.window = window
        
        let rootVC = MainTabBarController()
        window.rootViewController = rootVC
        
        UIApplication.appDelegate?.window = window
        //设置HUD
        SVProgressHUD.styleSetting()
    }
    
    //当某个 Scene 与 App 断开连接时，UIKit 会自动调用
    func sceneDidDisconnect(_ scene: UIScene) {
        if UIApplication.appDelegate?.window === window {
            let replacementWindow = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
                .first { candidate in
                    candidate !== window && !candidate.isHidden && candidate.windowLevel == .normal
                }
            UIApplication.appDelegate?.window = replacementWindow
        }
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }
}

