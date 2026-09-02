import Foundation
import NSObject_Rx
import RxCocoa
import RxSwift

@MainActor
final class LoginViewModel: BaseRootViewModel {
    // outputs
    let submitEnabled = BehaviorRelay(value: false)
    let submitting = BehaviorRelay(value: false)
    let loginResult = PublishSubject<AccountOperationResult>()

    // inputs 保存的当前表单状态
    private let username = BehaviorRelay(value: "")
    private let password = BehaviorRelay(value: "")
    private let service: AccountAuthenticationServicing

    override init() {
        service = AccountAuthenticationService()
        super.init()
        bindValidation()
    }

    init(service: AccountAuthenticationServicing) {
        self.service = service
        super.init()
        bindValidation()
    }

    // inputs
    func updateUsername(_ value: String) {
        username.accept(value.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    func updatePassword(_ value: String) {
        password.accept(value)
    }

    func login(_: Void) {
        guard submitEnabled.value, !submitting.value else { return }
        submitting.accept(true)

        service.login(username: username.value, password: password.value)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] result in
                    self?.submitting.accept(false)
                    self?.loginResult.onNext(result)
                },
                onFailure: { [weak self] _ in
                    self?.submitting.accept(false)
                    self?.loginResult.onNext(AccountOperationResult(
                        isSuccess: false,
                        message: "登录失败，请稍后重试"
                    ))
                }
            )
            .disposed(by: disposeBag)
    }
}

private extension LoginViewModel {
    func bindValidation() {
        Observable.combineLatest(username, password, submitting) { username, password, submitting in
            !username.isEmpty && !password.isEmpty && !submitting
        }
        .distinctUntilChanged()
        .bind(to: submitEnabled)
        .disposed(by: disposeBag)
    }
}
