//
//  Banner.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation

struct Banner: Codable {
    var id: Int?
    
    var title: String?
    
    var originId: Int?
    
    var link: String? { url }
        
    let desc: String?
    
    let imagePath: String?
    let isVisible: Int?
    let order: Int?
    
    let type: Int?
    let url: String?
}
