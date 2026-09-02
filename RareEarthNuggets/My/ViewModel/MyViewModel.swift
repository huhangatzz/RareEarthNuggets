//
//  MyViewModel.swift
//  RxResearch
//
//  Created by huhang on 2025/8/21.
//

import Foundation

import RxSwift
import RxCocoa
import NSObject_Rx
import Moya

@MainActor
final class MyViewModel: BaseTableRootViewModel {

    let currentDataSource = BehaviorRelay<[My]>(value: [])

    private let accountManager: AccountManager
    private let profileProvider: MoyaProvider<MyService>
    private let authenticationProvider: MoyaProvider<AccountService>

    init(
        accountManager: AccountManager? = nil,
        profileProvider: MoyaProvider<MyService>? = nil,
        authenticationProvider: MoyaProvider<AccountService>? = nil
    ) {
        let accountManager = accountManager ?? .shared
        self.accountManager = accountManager
        self.profileProvider = profileProvider ?? myProvider
        self.authenticationProvider = authenticationProvider ?? accountProvider
        
        super.init()

        accountManager.isLoginRelay
            .map(My.dataSource(isLoggedIn:))
            .distinctUntilChanged()
            .bind(to: currentDataSource)
            .disposed(by: disposeBag)
    }

    func loadData() {
        guard !isLoading.value else { return }
        isLoading.accept(true)

        Single.zip(fetchMyCoin(), fetchUnreadMessageCount())
            .do(onDispose: { [weak self] in
                self?.finishLoading()
            })
            .subscribe(
                onSuccess: { [weak self] result in
                    guard let self else { return }
                    accountManager.myCoinRelay.accept(result.0)
                    accountManager.myUnreadMessageCountRelay.accept(result.1)
                    networkError.onNext(nil)
                },
                onFailure: { [weak self] error in
                    self?.handleLoadingError(error)
                }
            )
            .disposed(by: disposeBag)
    }
}

private extension MyViewModel {
    func fetchMyCoin() -> Single<CoinRank> {
        profileProvider.rx.request(MyService.userCoinInfo)
            .map(BaseModel<CoinRank>.self)
            .map { $0.data ?? CoinRank() }
    }

    func fetchUnreadMessageCount() -> Single<Int> {
        profileProvider.rx.request(MyService.unreadCount)
            .map(BaseModel<Int>.self)
            .map { $0.data ?? 0 }
    }

    func finishLoading() {
        isLoading.accept(false)
        refreshSubject.onNext(.stopRefresh)
    }

    func handleLoadingError(_ error: Error) {
        accountManager.myCoinRelay.accept(nil)
        accountManager.myUnreadMessageCountRelay.accept(0)

        if let moyaError = error as? MoyaError {
            networkError.onNext(moyaError)
        }
    }
}

extension MyViewModel {
    func logout() -> Single<BaseModel<String>> {
        authenticationProvider.rx.request(AccountService.logout)
            .map(BaseModel<String>.self)
    }
}
