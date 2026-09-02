//
//  String+Extension.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation
import CryptoKit

extension String {
    var SHA256: String {
        Data(utf8).SHA256
    }
}

extension Data {
    var SHA256: String {
        CryptoKit.SHA256.hash(data: self)
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
