//
//  NetworkErrorPresenter.swift
//  RareEarthNuggets
//  展示网络错误视图
//  Created by huhang on 2025/8/27.
//

import UIKit
import RxSwift
import SnapKit
import RswiftResources

final class NetworkErrorPresenter {
    private weak var containerView: UIView?
    private let retryObserver: AnyObserver<Void>
    private var errorView: NetworkErrorView?
    
    init(containerView: UIView, retryObserver: AnyObserver<Void>) {
        self.containerView = containerView
        self.retryObserver = retryObserver
    }
    
    func setVisible(_ isVisible: Bool) {
        guard isVisible else {
            errorView?.isHidden = true
            return
        }
        
        let errorView = makeErrorViewIfNeeded()
        errorView.isHidden = false
        containerView?.bringSubviewToFront(errorView)
    }
    
    private func makeErrorViewIfNeeded() -> NetworkErrorView {
        if let errorView { return errorView }
        let errorView = NetworkErrorView()
        if let containerView {
            containerView.addSubview(errorView)
            errorView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
        }
        
        //避免循环引用
        errorView.onRetry = { [retryObserver] in
            retryObserver.onNext(())
        }
        self.errorView = errorView
        return errorView
    }
}

final class NetworkErrorView: UIView {
    var onRetry: (() -> Void)?
    
    private let imageView: UIImageView = {
        let imageView = UIImageView(image: R.image.icon_no_network_img())
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        createUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func createUI() {
        backgroundColor = .defaultBackgroundColor
        addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(retryAction)))
    }
    
    @objc private func retryAction() {
        onRetry?()
    }
}
