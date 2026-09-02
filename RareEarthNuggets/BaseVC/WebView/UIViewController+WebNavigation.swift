import UIKit

extension UIViewController {
    /// Web 模块自己的导航入口，避免 BaseViewController 依赖具体业务网页控制器。
    @discardableResult
    func pushToWebViewController(
        urlString: String?,
        title: String? = nil
    ) -> WebViewController? {
        guard let urlString,
              let url = URL(string: urlString) else {
            return nil
        }

        let controller = WebViewController(url: url, title: title)
        navigationController?.pushViewController(controller, animated: true)
        return controller
    }
}
