import Foundation
import Moya
import RxSwift

@MainActor
protocol AccountAuthenticationServicing {
    func login(username: String, password: String) -> Single<AccountOperationResult>
    func register(username: String, password: String, confirmation: String) -> Single<AccountOperationResult>
}

@MainActor
final class AccountAuthenticationService: AccountAuthenticationServicing {
    private let accountManager: AccountManager
    private let provider: MoyaProvider<AccountService>

    init(accountManager: AccountManager, provider: MoyaProvider<AccountService>) {
        self.accountManager = accountManager
        self.provider = provider
    }

    convenience init() {
        self.init(accountManager: .shared, provider: accountProvider)
    }

    func login(username: String, password: String) -> Single<AccountOperationResult> {
        Single.create { [accountManager] observer in
            accountManager.optimizeLogin(username: username, password: password) { succeeded in
                observer(.success(AccountOperationResult(
                    isSuccess: succeeded,
                    message: succeeded ? "登录成功" : "登录失败，请检查用户名和密码"
                )))
            }
            return Disposables.create()
        }
    }

    func register(username: String, password: String, confirmation: String) -> Single<AccountOperationResult> {
        provider.rx.request(AccountService.register(username, password, confirmation))
            .map(BaseModel<AccountInfo>.self)
            .flatMap { [weak self] model -> Single<AccountOperationResult> in
                guard model.isSuccess else {
                    return .just(AccountOperationResult(isSuccess: false, message: model.errorMsg ?? "注册失败"))
                }
                guard let self else {
                    return .just(AccountOperationResult(isSuccess: false, message: "注册成功，但自动登录失败"))
                }
                return login(username: username, password: password)
                    .map {
                        AccountOperationResult(
                            isSuccess: $0.isSuccess,
                            message: $0.isSuccess ? "注册并登录成功" : "注册成功，请返回登录"
                        )
                    }
            }
            .catchAndReturn(AccountOperationResult(isSuccess: false, message: "注册失败，请稍后重试"))
    }
}
