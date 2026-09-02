//
//  WebViewController.swift
//  RxResearch
//
//  Created by huhang on 2025/8/18.
//

import UIKit
import WebKit

import RxSwift
import RxCocoa
import NSObject_Rx

import SnapKit
import SVProgressHUD
import MarqueeLabel
import MJRefresh

final class WebViewController: BaseRootViewController {
    
    private let initialURL: URL
    private let pageTitle: String?
    
    private lazy var progressView: UIProgressView = {
        let view = UIProgressView(frame: .zero)
        view.tintColor = .systemBlue
        return view
    }()
    
    private lazy var webView: WKWebView = {
        let config = WKWebViewConfiguration()
        config.userContentController.addUserScript(adaptsDeviceWidthJS())
        
        let preferences = WKPreferences()
        preferences.javaScriptCanOpenWindowsAutomatically = true
        config.preferences = preferences
        
        let webView = WKWebView(frame: CGRect.zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.isScrollEnabled = true
        webView.scrollView.showsVerticalScrollIndicator = false
        if #available(iOS 16.4, *) {
            /// 在Safari浏览器中可以进行开发模式,目前这个配置项必须加入
            #if DEBUG
            webView.isInspectable = true
            #endif
        } else {
            // Fallback on earlier versions
        }
        return webView
    }()
    
    private lazy var lengthyLabel: MarqueeLabel = {
        let width = max(view.bounds.width - 100, 0)
        let label = MarqueeLabel(frame: CGRect(x: 0, y: 0, width: width, height: 44), duration: 8.0, fadeLength: 10.0)
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        return label
    }()
    
    init(url: URL, title: String? = nil) {
        initialURL = url
        pageTitle = title
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        binding()
    }
    
    @objc
    override func leftBackItemAction(_ item: UIBarButtonItem) {
        if webView.canGoBack {
            webView.goBack()
        } else {
            super.leftBackItemAction(item)
        }
    }

}

extension WebViewController {
    private func setupUI() {
        /// 走马灯的Label
        lengthyLabel.text = pageTitle ?? ""
        navigationItem.titleView = lengthyLabel
        
        /// 刷新页面
        webView.scrollView.mj_header = MJRefreshNormalHeader()

        /// 页面布局
        view.addSubview(webView)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        view.addSubview(progressView)
        progressView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.height.equalTo(2)
        }
        
        /// 加载url
        let request = URLRequest(url: initialURL)
        webView.load(request)
        
    }
    
    private func binding() {
        webView.scrollView.mj_header?.rx.refresh
            .bind(to: rx.reload)
            .disposed(by: rx.disposeBag)
        
        webView.rx.observeWeakly(Bool.self, "canGoBack")
            .subscribe(onNext: { [weak self] newValue in
                if let canGoBack = newValue {
                    self?.navigationController?.interactivePopGestureRecognizer?.isEnabled = !canGoBack
                }
            })
            .disposed(by: rx.disposeBag)
        
        webView.rx.observe(Double.self, #keyPath(WKWebView.estimatedProgress)).subscribe { [weak self] event in
            switch event {
                
            case .next(let value):
                if let value {
                    if value < 1 {
                        self?.progressView.isHidden = false
                    }
                    self?.progressView.setProgress(Float(value), animated: true)
                    
                    if value >= 1 {
                        UIView.animate(withDuration: 0.5, delay: 1.5, options: .curveEaseInOut) {
                            self?.progressView.isHidden = true
                        } completion: { finish in
                            if finish == true {
                                self?.progressView.progress = 0
                            }
                        }
                    }
                }
            case .error:
                self?.progressView.isHidden = true
            case .completed:
                self?.progressView.isHidden = true
            }
        }
        .disposed(by: rx.disposeBag)
        
        /// 分享
        let toShare = UIBarButtonItem(barButtonSystemItem: .action, target: nil, action: nil)

        toShare.rx.tap.subscribe(onNext: { [weak self] _ in
            self?.shareAction()
        })
        .disposed(by: rx.disposeBag)
        
        navigationItem.rightBarButtonItem = toShare
    }
}

extension WebViewController {
    private func shareAction() {
        let url = webView.url ?? initialURL
        let title = webView.title ?? pageTitle ?? url.absoluteString
        
        let activityItems: [Any] = [title, url]
        let activityContrller = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        activityContrller.completionWithItemsHandler = { _, completed, _, _ in
            if completed {
                SVProgressHUD.showText("分享成功!")
            } else {
                // SVProgressHUD.showText("分享失败!")
                /// 此处回调的complete为Bool值,false也有可能是点击了close按钮导致,所以这里暂时就不toast内容了
                debugLog("分享未完成")
            }
        }
        present(activityContrller, animated: true, completion: nil)
    }
}

extension WebViewController {
    fileprivate func reload() {
        webView.reload()
    }
}

// MARK: - 其实在RxCocoa中有WebView+Rx的分类,专门来将WebView的代理进行rx的编写方式,就和UITablevDelegate差不多,这里只是没有使用
extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Swift.Void) {
        decisionHandler(.allow)
        return
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        progressView.isHidden = false
        progressView.progress = 0
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        endRefreshing()
        lengthyLabel.text = webView.title ?? pageTitle ?? ""
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        endRefreshing()
        progressView.isHidden = true
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        endRefreshing()
        progressView.isHidden = true
    }
}

// MARK: - WKUIDelegate
extension WebViewController: WKUIDelegate {
    /// 拦截当前页面的_blank弹出窗口,然后通过弹出的窗口新建新的WebView,WKWebView 如何支持window.open方法
    ///
    /// - Parameters:
    ///   - webView: WKWebView
    ///   - configuration: WKWebViewConfiguration的配置
    ///   - navigationAction: 导航行为 注意这个里面包含的WKNavigationType
    ///   - windowFeatures: 窗口特性
    /// - Returns: 新的WKWebView
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil || navigationAction.targetFrame?.isMainFrame == false {
            webView.load(navigationAction.request)
        }
        return nil
    }
    
    /// 处理js里的alert
    ///
    /// - Parameters:
    ///   - webView: WKWebView
    ///   - message: web端回传的文字
    ///   - frame: web端的frame信息
    ///   - completionHandler: 回调
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = UIAlertController(title: webView.title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in completionHandler() })
        present(alert, animated: true)
    }
    
    /// 处理js里的confirm
    ///
    /// - Parameters:
    ///   - webView: WKWebView
    ///   - message: web端回传的文字
    ///   - frame: web端的frame信息
    ///   - completionHandler: 回调
    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let alert = UIAlertController(title: webView.title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel) { _ in completionHandler(false) })
        alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in completionHandler(true) })
        present(alert, animated: true)
    }
    
    /// 处理js里的 textInput
    ///
    /// - Parameters:
    ///   - webView: WKWebView
    ///   - prompt: 说明文字
    ///   - defaultText: 默认文字 placeholder
    ///   - frame: web端的frame信息
    ///   - completionHandler: 回调
    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        let alert = UIAlertController(title: webView.title, message: prompt, preferredStyle: .alert)
        alert.addTextField { $0.text = defaultText }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel) { _ in completionHandler(nil) })
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak alert] _ in
            completionHandler(alert?.textFields?.first?.text)
        })
        present(alert, animated: true)
    }
}

extension WebViewController {
    private func endRefreshing() {
        webView.scrollView.mj_header?.endRefreshing()
    }
}

extension WebViewController {
    private func adaptsDeviceWidthJS() -> WKUserScript {
        /// 适配设备宽度的js
        let js = """
        var script = document.createElement('meta');
        script.name = 'viewport';
        script.content="width=device-width, user-scalable=no";
        document.getElementsByTagName('head')[0].appendChild(script);
        """
        return WKUserScript(source: js, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
    }
}

extension Reactive where Base == WebViewController {
    var reload: Binder<Void> {
        return Binder(base) { base, _ in
            base.reload()
        }
    }
}
