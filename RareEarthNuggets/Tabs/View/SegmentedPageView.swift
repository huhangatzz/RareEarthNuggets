//
//  SegmentedPageView.swift
//  RareEarthNuggets
//  可复用的分段分页视图
//  Created by huhang on 2025/8/31.
//

import UIKit
import JXSegmentedView
import SnapKit

// 统一管理标题栏样式、指示器和横向分页容器
final class SegmentedPageView: UIView {
    private let segmentedDataSource = JXSegmentedTitleDataSource()
    private let segmentedView = JXSegmentedView()

    private(set) lazy var contentScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.isPagingEnabled = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.scrollsToTop = false
        scrollView.bounces = true
        scrollView.contentInsetAdjustmentBehavior = .never
        return scrollView
    }()

    private var pageViews: [UIView] = []
    private var pageViewControllers: [Int: UIViewController] = [:]
    private weak var parentViewController: UIViewController?
    private var makeViewController: ((Int) -> UIViewController?)?
    private var didDisplayViewController: ((UIViewController) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layoutPageViews()
    }

    // 更新分页内容。页面控制器只会在首次展示时创建。
    func reload(
        titles: [String],
        parentViewController: UIViewController,
        defaultSelectedIndex: Int = 0,
        makeViewController: @escaping (Int) -> UIViewController?,
        didDisplay: ((UIViewController) -> Void)? = nil
    ) {
        removeCurrentPages()

        self.parentViewController = parentViewController
        self.makeViewController = makeViewController
        didDisplayViewController = didDisplay
        pageViews = titles.map { _ in UIView() }
        pageViews.forEach(contentScrollView.addSubview)

        segmentedDataSource.titles = titles
        let selectedIndex = titles.indices.contains(defaultSelectedIndex)
            ? defaultSelectedIndex
            : 0
        segmentedView.defaultSelectedIndex = selectedIndex
        segmentedView.reloadData()

        setNeedsLayout()
        layoutIfNeeded()

        if titles.indices.contains(selectedIndex) {
            showPageIfNeeded(at: selectedIndex)
        }
    }
}

private extension SegmentedPageView {
    func setupUI() {
        backgroundColor = .defaultBackgroundColor

        // 分段视图
        segmentedDataSource.isTitleColorGradientEnabled = true
        segmentedDataSource.titleNormalColor = .defaultTitleColor
        segmentedDataSource.titleSelectedColor = .systemBlue
        segmentedView.dataSource = segmentedDataSource
        segmentedView.delegate = self
        segmentedView.backgroundColor = .defaultBackgroundColor

        // 指示器
        let indicator = JXSegmentedIndicatorLineView()
        indicator.indicatorWidth = JXSegmentedViewAutomaticDimension
        indicator.lineStyle = .lengthen
        indicator.indicatorColor = .systemBlue
        segmentedView.indicators = [indicator]
        segmentedView.contentScrollView = contentScrollView

        addSubview(segmentedView)
        segmentedView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(44)
        }

        addSubview(contentScrollView)
        contentScrollView.snp.makeConstraints { make in
            make.top.equalTo(segmentedView.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }

    func layoutPageViews() {
        let pageSize = contentScrollView.bounds.size
        guard pageSize.width > 0, pageSize.height > 0 else { return }

        for (index, pageView) in pageViews.enumerated() {
            pageView.frame = CGRect(
                x: pageSize.width * CGFloat(index),
                y: 0,
                width: pageSize.width,
                height: pageSize.height
            )
        }
        contentScrollView.contentSize = CGSize(
            width: pageSize.width * CGFloat(pageViews.count),
            height: pageSize.height
        )
    }

    func showPageIfNeeded(at index: Int) {
        guard pageViews.indices.contains(index),
              pageViewControllers[index] == nil,
              let parentViewController,
              let controller = makeViewController?(index) else { return }

        let container = pageViews[index]
        parentViewController.addChild(controller)
        container.addSubview(controller.view)
        controller.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        controller.didMove(toParent: parentViewController)
        pageViewControllers[index] = controller
        didDisplayViewController?(controller)
    }

    func removeCurrentPages() {
        pageViewControllers.values.forEach { controller in
            controller.willMove(toParent: nil)
            controller.view.removeFromSuperview()
            controller.removeFromParent()
        }
        pageViewControllers.removeAll()
        pageViews.forEach { $0.removeFromSuperview() }
        pageViews.removeAll()
        makeViewController = nil
        didDisplayViewController = nil
        contentScrollView.contentSize = .zero
    }
}

extension SegmentedPageView: JXSegmentedViewDelegate {
    func segmentedView(_ segmentedView: JXSegmentedView, didSelectedItemAt index: Int) {
        showPageIfNeeded(at: index)
    }
}
