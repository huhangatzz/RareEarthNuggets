import Foundation
import NSObject_Rx
import RxCocoa
import RxSwift

@MainActor
final class RegisterViewModel: BaseRootViewModel {
    // outputs
    let submitEnabled = BehaviorRelay(value: false)
    let submitting = BehaviorRelay(value: false)
    let registerResult = PublishSubject<AccountOperationResult>()

    // inputs 保存的当前表单状态
    private let username = BehaviorRelay(value: "")
    private let password = BehaviorRelay(value: "")
    private let confirmation = BehaviorRelay(value: "")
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

    func updateConfirmation(_ value: String) {
        confirmation.accept(value)
    }

    func register(_: Void) {
        guard submitEnabled.value, !submitting.value else { return }
        submitting.accept(true)

        service.register(
            username: username.value,
            password: password.value,
            confirmation: confirmation.value
        )
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] result in
                    self?.submitting.accept(false)
                    self?.registerResult.onNext(result)
                },
                onFailure: { [weak self] _ in
                    self?.submitting.accept(false)
                    self?.registerResult.onNext(AccountOperationResult(
                        isSuccess: false,
                        message: "注册失败，请稍后重试"
                    ))
                }
            )
            .disposed(by: disposeBag)
    }
}

private extension RegisterViewModel {
    func bindValidation() {
        Observable.combineLatest(username, password, confirmation, submitting) {
            username, password, confirmation, submitting in
            !username.isEmpty &&
                !password.isEmpty &&
                password == confirmation &&
                !submitting
        }
        .distinctUntilChanged()
        .bind(to: submitEnabled)
        .disposed(by: disposeBag)
    }
}
