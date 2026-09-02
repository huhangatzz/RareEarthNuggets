//
//  InnerViewEvent.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/31.
//

import Foundation

enum InnerViewEvent: InnerEventConvertible {
    /// 可以在这里扩展枚举,针对不同的事件进行处理,也可以直接通过遵守InnerEventConvertible新建一个事件,处理业务
    case custom([String: Any])
}
