//
//  TreeLeftAlignedFlowLayout.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/31.
//

import UIKit

/// UICollectionViewFlowLayout 默认会拉伸一行中的 item 间距以填满宽度。
/// 体系标签需要固定间距，因此将每行元素依次向左排列。
final class TreeLeftAlignedFlowLayout: UICollectionViewFlowLayout {
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let attributes = super.layoutAttributesForElements(in: rect) else { return nil }

        var left = sectionInset.left
        var currentRowY: CGFloat = -.greatestFiniteMagnitude

        attributes
            .filter { $0.representedElementCategory == .cell }
            .forEach { attribute in
                if abs(attribute.frame.minY - currentRowY) > 1 {
                    currentRowY = attribute.frame.minY
                    left = sectionInset.left
                }

                attribute.frame.origin.x = left
                left = attribute.frame.maxX + minimumInteritemSpacing
            }

        return attributes
    }
}
