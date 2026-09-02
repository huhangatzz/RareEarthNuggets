//
//  AccountManager.swift
//  RxResearch
//
//  Created by huhang on 2025/8/10.
//

import Foundation
import RxSwift
import RxCocoa
import Moya
import NSObject_Rx

/// 账户管理器（遵循 AccountManageable 协议，支持依赖注入）
final class AccountManager: AccountManageable {
    
    /// 默认是有联网的
    let networkIsReachableRelay = BehaviorRelay(value: true)
    
    /// 是否登录的BehaviorRelay属性
    let isLoginRelay = BehaviorRelay(value: false)
    
    /// 这个是尝试在一个接口调用另一个接口获取的模型
    let myCoinRelay = BehaviorRelay<CoinRank?>(value: nil)
    let myUnreadMessageCountRelay = BehaviorRelay<Int>(value: 0)
    
    /// 悼念模式 (公祭日app全部展示黑白灰色的样式)
    var isGrayModeRelay = BehaviorRelay(value: false)
    
    /// 体系Cell的布局模式
    @CodableUserDefault(key: "kLayoutType", defaultValue: .wrap)
    var layoutType: LayoutType
    
    /// 本地保存用户名
    @UserDefault(key: kUsername, defaultValue: nil)
    var username: String?

    /// 密码只保存在系统 Keychain，不再写入 UserDefaults。
    var password: String? {
        get { try? keychainStore.string(forKey: kPassword) }
        set {
            do {
                if let newValue {
                    try keychainStore.set(newValue, forKey: kPassword)
                } else {
                    try keychainStore.removeValue(forKey: kPassword)
                }
            } catch {
                debugLog("Keychain password operation failed: \(error.localizedDescription)")
            }
        }
    }

    private let keychainStore = KeychainStore.standard
    
    /// 单例
    static let shared = AccountManager()
    
    /// 对外只读用户信息属性
    private(set) var accountInfo: AccountInfo?
    
    /// 私有化初始化方法
    private init() {
        migrateLegacyPasswordIfNeeded()
    }
}

extension AccountManager {
    
    /// 登录成功,保存登录信息
    func saveLoginUsernameAndPassword(info: AccountInfo?, username: String, password: String) {
        accountInfo = info
        accountInfo?.username = username
                
        self.username = username
        self.password = password
        
        /// 需要注意赋值顺序,将info赋值给单例后,再改变isLogin的状态才能获取正确的请求头
        isLoginRelay.accept(true)
    }
    
    func saveFlutterLoginUsernameAndPassword(info: AccountInfo?, username: String, password: String) {
        accountInfo = info
        accountInfo?.username = username
        
        self.username = username
        self.password = password
        
        /// 需要注意赋值顺序,将info赋值给单例后,再改变isLogin的状态才能获取正确的请求头
        isLoginRelay.accept(true)
    }
    
    /// 登出成功,清理登录信息
    func clearAccountInfo() {
        isLoginRelay.accept(false)
        accountInfo = nil
        myCoinRelay.accept(nil)
        myUnreadMessageCountRelay.accept(0)
        /// 清除普通偏好中的用户名和 Keychain 中的密码。
        $username.remove()
        password = nil
        
    }
}

private extension AccountManager {
    /// 将旧版本保存在 UserDefaults 中的明文密码一次性迁移到 Keychain。
    func migrateLegacyPasswordIfNeeded() {
        let defaults = UserDefaults.standard
        guard let legacyPassword = defaults.string(forKey: kPassword) else { return }

        do {
            if try keychainStore.string(forKey: kPassword) == nil {
                try keychainStore.set(legacyPassword, forKey: kPassword)
            }
            defaults.removeObject(forKey: kPassword)
        } catch {
            // Keychain 写入失败时暂时保留旧值，避免升级后无法自动登录。
        }
    }
}

extension AccountManager {
    /// 自动登录
    func autoLogin() {
        guard let username = self.username,
              let password = self.password else {
            return
        }
        optimizeLogin(username: username, password: password, showLoading: false)
    }
    
    /// 调用登录接口,该接口目前没有使用
    func login(username: String, password: String, showLoading: Bool = true) {
        accountProvider.rx.request(AccountService.login(username, password, showLoading))
            .map(BaseModel<AccountInfo>.self)
            .subscribe { event in
                let message: String
                switch event {
                case .success(let baseModel):
                    if baseModel.isSuccess {
                        AccountManager.shared.saveLoginUsernameAndPassword(info: baseModel.data, username: username, password: password)
                        message = "登录成功"
                    } else {
                        message = baseModel.errorMsg ?? "登录失败"
                    }
                case .failure:
                    message = "登录失败"
                }
                
                guard showLoading else {
                    return
                }
                
                DispatchQueue.main.async {
                    Toast.show(message)
                }
                
            }
            .disposed(by: disposeBag)
    }
}

/// 尝试调用一个接口后再调用另外一个接口
extension AccountManager {
    
    /// 优化后的登录接口,将登录与获取个人积分的接口进行串行
    /// - Parameters:
    ///   - username: 用户名
    ///   - password: 密码
    ///   - showLoading: 是否使用SV
    ///   - completion: 完成后的回调
    func optimizeLogin(username: String, password: String, showLoading: Bool = true, completion: ((Bool) -> Void)? = nil) {
        accountProvider.rx.request(AccountService.login(username, password, showLoading))
            .retry(2)
            .map(BaseModel<AccountInfo>.self)
            .asObservable()
            .flatMapLatest { (baseModel) -> Single<(Bool, CoinRank, Int)> in
                guard baseModel.isSuccess else {
                    return .just((false, CoinRank(), 0))
                }
                AccountManager.shared.saveLoginUsernameAndPassword(info: baseModel.data, username: username, password: password)
                return Single.zip(self.getMyCoin(), self.getMyUnreadMessageCount())
                    .map { (true, $0, $1) }
            }
            .asSingle()
            .subscribe { event in
                switch event {
                case .success((let succeeded, let myCoin, let count)):
     
                    self.myCoinRelay.accept(succeeded ? myCoin : nil)
                    self.myUnreadMessageCountRelay.accept(succeeded ? count : 0)
                    completion?(succeeded)
                    
                case .failure:
                    self.myCoinRelay.accept(nil)
                    self.myUnreadMessageCountRelay.accept(0)
                    completion?(false)
                }
            }
            .disposed(by: disposeBag)
    }
}

extension AccountManager {
    
    private func getMyCoin() -> Single<CoinRank> {
        myProvider.rx.request(MyService.userCoinInfo)
            .map(BaseModel<CoinRank>.self)
            .map { $0.data }
            .compactMap { $0 }
            .catchAndReturn(CoinRank())
            .asObservable()
            .asSingle()
    }
    
    private func getMyUnreadMessageCount() -> Single<Int> {
        myProvider.rx.request(MyService.unreadCount)
            .map(BaseModel<Int>.self)
            .map { $0.data }
            .compactMap { $0 }
            .catchAndReturn(0)
            .asObservable()
            .asSingle()
    }
}

extension AccountManager {
    /// 更新收藏夹
    func updateCollectIds(_ collectIds: [Int]) {
        AccountManager.shared.accountInfo?.collectIds = collectIds
    }
}

extension AccountManager {
    /// 已登录请求头处理
    var cookieHeaderValue: String {
        guard let resolvedUsername = accountInfo?.username ?? self.username,
              let resolvedPassword = password else { return "" }
        return "loginUserName=\(resolvedUsername);loginUserPassword=\(resolvedPassword)"
    }
}

extension AccountManager: HasDisposeBag {}
