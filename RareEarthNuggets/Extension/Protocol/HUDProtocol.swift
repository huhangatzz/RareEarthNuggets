//
//  HUD.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/26.
//

import Foundation

protocol HUDProtocol {
    static func beginLoading()
    static func stopLoading()
    static func showText(_ text: String)
}
