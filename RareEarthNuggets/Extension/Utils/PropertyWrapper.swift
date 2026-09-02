//
//  PropertyWrapper.swift
//  RareEarthNuggets
//  属性包装器
//  Created by huhang on 2025/8/31.
//

import Foundation

/// UserDefaults.standard的简化写法
@propertyWrapper
struct UserDefault<T> {
    let key: String
    
    let defaultValue: T
  
    var wrappedValue: T {
        get {
            return UserDefaults.standard.object(forKey: key) as? T ?? defaultValue
            
        } set {
            UserDefaults.standard.set(newValue, forKey: key)
        }
    }
    
    /// 这里如果不定义projectedValue,那么外部要获取UserDefault<T> 类型,只能使用_some,定义了就可以使用$some
    var projectedValue: Self { self }
    
    /// 移除
    func remove() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

@propertyWrapper
struct CodableUserDefault<T: Codable> {
    let key: String
    
    let defaultValue: T
  
    var wrappedValue: T {
        get {
            let value: T
            if let data = UserDefaults.standard.data(forKey: key) {
                value = (try? JSONDecoder().decode(T.self, from: data)) ?? defaultValue
            } else {
                value = defaultValue
            }
            return value
            
        } set {
            guard let data = try? JSONEncoder().encode(newValue) else {
                assertionFailure("CodableUserDefault 编码失败: \(key)")
                return
            }
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    /// 这里如果不定义projectedValue,那么外部要获取UserDefault<T> 类型,只能使用_some,定义了就可以使用$some
    var projectedValue: Self { self }
    
    /// 移除
    func remove() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
