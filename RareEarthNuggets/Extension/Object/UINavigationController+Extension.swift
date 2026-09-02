//
//  UINavigationController+Extension.swift
//  RareEarthNuggets
//  移除多余的控制器
//  Created by huhang on 2025/8/27.
//

import UIKit

extension UINavigationController {
    func removeViewController(_ controller: UIViewController, animated flag: Bool) {
        var controllers = viewControllers
        var controllerToRemove: UIViewController?
        
        for obj in controllers where obj == controller {
            controllerToRemove = obj
        }
        
        if let controllerToRemove = controllerToRemove {
            if let index = controllers.firstIndex(of: controllerToRemove) {
                controllers.remove(at: index)
                setViewControllers(controllers, animated: flag)
            }
        }
    }
    
    func removeViewControllerByTypes(_ types: [UIViewController.Type], animated flag: Bool) {
        var controllers = viewControllers
        var controllersToRemove: [UIViewController] = []
        
        for obj in controllers {
            let type = type(of: obj)
            
            if types.contains(where: { $0 == type}) {
                controllersToRemove.append(obj)
            }
        }
        
        for removeVC in controllersToRemove {
            if let index = controllers.firstIndex(of: removeVC) {
                controllers.remove(at: index)
            }
        }
        
        setViewControllers(controllers, animated: flag)
    }
    
    func removeViewControllerByClassNames(_ classNames: [String], animated flag: Bool) {
        var controllers = viewControllers
        var controllersToRemove: [UIViewController] = []
        
        for obj in controllers where classNames.contains(obj.className) {
            controllersToRemove.append(obj)
        }
        
        for removeVC in controllersToRemove {
            if let index = controllers.firstIndex(of: removeVC) {
                controllers.remove(at: index)
            }
        }
        
        setViewControllers(controllers, animated: flag)
    }
}
