import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx

final class RegisterController: BaseRootViewController {
    private var registerView: RegisterView {
        guard let registerView = view as? RegisterView else {
            fatalError("RegisterController 必须使用 RegisterView")
        }
        return registerView
    }
    private lazy var viewModel = RegisterViewModel()

    override func loadView() {
        view = RegisterView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "注册"
        bindRegister()
    }

    private func bindRegister() {
        // 线路 1：用户名输入
        registerView.usernameField.rx.text.orEmpty
            .bind(onNext: viewModel.inputs.updateUsername)
            .disposed(by: rx.disposeBag)

        // 线路 2：密码输入
        registerView.passwordField.rx.text.orEmpty
            .bind(onNext: viewModel.inputs.updatePassword)
            .disposed(by: rx.disposeBag)

        // 线路 3：确认密码输入
        registerView.confirmPasswordField.rx.text.orEmpty
            .bind(onNext: viewModel.inputs.updateConfirmation)
            .disposed(by: rx.disposeBag)

        // 线路 4：点击注册
        registerView.actionButton.rx.tap
            .bind(onNext: viewModel.inputs.register)
            .disposed(by: rx.disposeBag)

        // 线路 5：表单是否允许提交
        viewModel.outputs.submitEnabled
            .asDriver()
            .drive(onNext: { [weak self] in self?.registerView.setActionEnabled($0) })
            .disposed(by: rx.disposeBag)

        // 线路 6：注册请求状态
        viewModel.outputs.submitting
            .asDriver()
            .drive(onNext: { [weak self] in
                self?.view.endEditing(true)
                self?.registerView.setLoading($0)
            })
            .disposed(by: rx.disposeBag)

        // 线路 7：注册结果
        viewModel.outputs.registerResult
            .asSignal(onErrorSignalWith: .empty())
            .emit(onNext: { [weak self] in self?.handleAuthenticationResult($0) })
            .disposed(by: rx.disposeBag)

        // 线路 8：键盘下一步与完成
        registerView.usernameField.rx.controlEvent(.editingDidEndOnExit)
            .bind { [weak self] in self?.registerView.passwordField.becomeFirstResponder() }
            .disposed(by: rx.disposeBag)
        registerView.passwordField.rx.controlEvent(.editingDidEndOnExit)
            .bind { [weak self] in self?.registerView.confirmPasswordField.becomeFirstResponder() }
            .disposed(by: rx.disposeBag)
        
        //隐藏键盘
        registerView.confirmPasswordField.rx.controlEvent(.editingDidEndOnExit)
            .bind { [weak self] in self?.view.endEditing(true) }
            .disposed(by: rx.disposeBag)
    }

    private func handleAuthenticationResult(_ result: AccountOperationResult) {
        result.isSuccess ? Toast.success(result.message) : Toast.error(result.message)
        guard result.isSuccess else { return }
        navigationController?.popToRootViewController(animated: true)
    }
}
