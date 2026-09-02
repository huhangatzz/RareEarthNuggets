//
//  NSObject+Extension.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/27.
//

import Foundation

extension NSObject {
    
    /// 对象获取类的字符串名称
    public var className: String { runtimeType.className }
    
    /// NSObject对象获取类型
    public var runtimeType: NSObject.Type { type(of: self) }
    
    /// 类获取类的字符串名称
    public static var className: String { String(describing: self) }
}

protocol DeinitPrintable {
    func deinitDDLog()
}

extension DeinitPrintable where Self: NSObject {
    func deinitDDLog() {
        NSLogDebug("⚠️\(className)被销毁了")
    }
}

extension NSObject: DeinitPrintable {}

// MARK: - 通过命名空间或者模块名称,以及类名创建示例
func creatInstance<T: NSObject>(moduleName: String? = Bundle.main.infoDictionary?["CFBundleExecutable"] as? String, className: String) -> T? {
    guard let moduleName = moduleName,
          let `class` = NSClassFromString(moduleName + "." + className),
          let typeClass = `class` as? T.Type else {
        return nil
    }

    return typeClass.init()
}
