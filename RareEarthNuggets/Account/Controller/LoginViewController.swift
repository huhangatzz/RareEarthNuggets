import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx

final class LoginViewController: BaseRootViewController {
    private var loginView: LoginView {
        guard let loginView = view as? LoginView else {
            fatalError("LoginViewController 必须使用 LoginView")
        }
        return loginView
    }
    private lazy var viewModel = LoginViewModel()

    override func loadView() {
        view = LoginView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "登录"
        bindLogin()
    }

    private func bindLogin() {
        // 线路 1：用户名输入
        loginView.usernameField.rx.text.orEmpty
            .bind(onNext: viewModel.inputs.updateUsername)
            .disposed(by: rx.disposeBag)

        // 线路 2：密码输入
        loginView.passwordField.rx.text.orEmpty
            .bind(onNext: viewModel.inputs.updatePassword)
            .disposed(by: rx.disposeBag)

        // 线路 3：点击登录
        loginView.actionButton.rx.tap
            .bind(onNext: viewModel.inputs.login)
            .disposed(by: rx.disposeBag)

        // 线路 4：表单是否允许提交
        viewModel.outputs.submitEnabled
            .asDriver()
            .drive(onNext: { [weak self] in self?.loginView.setActionEnabled($0) })
            .disposed(by: rx.disposeBag)

        // 线路 5：登录请求状态
        viewModel.outputs.submitting
            .asDriver()
            .drive(onNext: { [weak self] in
                self?.view.endEditing(true)
                self?.loginView.setLoading($0)
            })
            .disposed(by: rx.disposeBag)

        // 线路 6：登录结果
        viewModel.outputs.loginResult
            .asSignal(onErrorSignalWith: .empty())
            .emit(onNext: { [weak self] in self?.handleAuthenticationResult($0) })
            .disposed(by: rx.disposeBag)

        // 线路 7：跳转注册页
        loginView.registerButton.rx.tap
            .bind { [weak self] in self?.navigationController?.pushViewController(RegisterController(), animated: true) }
            .disposed(by: rx.disposeBag)

        // 线路 8：键盘下一步与完成
        loginView.usernameField.rx.controlEvent(.editingDidEndOnExit)
            .bind { [weak self] in self?.loginView.passwordField.becomeFirstResponder() }
            .disposed(by: rx.disposeBag)
        
        // 隐藏键盘
        loginView.passwordField.rx.controlEvent(.editingDidEndOnExit)
            .bind { [weak self] in self?.view.endEditing(true) }
            .disposed(by: rx.disposeBag)
    }

    private func handleAuthenticationResult(_ result: AccountOperationResult) {
        result.isSuccess ? Toast.success(result.message) : Toast.error(result.message)
        guard result.isSuccess else { return }
        navigationController?.popToRootViewController(animated: true)
    }
}
