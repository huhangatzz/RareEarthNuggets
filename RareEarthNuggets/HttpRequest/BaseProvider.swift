//
//  BaseProvider.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import Foundation
import Moya
import RxCocoa

// 活动指示器插件
let activityPlugin = activityHUDPlugin

// 响应拦截器插件
let responseInterceptorPlugin = ResponseInterceptorPlugin { message in NSLogDebug(message) }

// 响应缓存插件
let responseCachePlugin = ResponseCachePlugin()

// 插件集合
let plugins: [PluginType] = [activityPlugin, responseInterceptorPlugin, responseCachePlugin]

// 首页
let homeProvider = MoyaProvider<HomeService>(plugins: plugins)

// 分段标签与文章列表
let tabsProvider = MoyaProvider<TabsService>(plugins: plugins)

// 我的
let myProvider = MoyaProvider<MyService>(plugins: plugins)

// 账号
let accountProvider = MoyaProvider<AccountService>(plugins: plugins)
