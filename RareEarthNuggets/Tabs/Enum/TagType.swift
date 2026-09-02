//
//  TagType.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation

enum TagType {
    case project
    case publicNumber
    case tree
}

extension TagType {
    var title: String {
        switch self {
        case .project:
            return "项目"
        case .publicNumber:
            return "公众号"
        case .tree:
            return "体系"
        }
    }
    
    var pageNum: Int {
        switch self {
        case .project:
            return 1
        case .publicNumber:
            return 1
        case .tree:
            return 0
        }
    }
}
