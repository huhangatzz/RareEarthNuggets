//
//  HomeViewModel.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import UIKit
import RxSwift
import RxCocoa
import NSObject_Rx
import Moya

class HomeViewModel: BaseTableRootViewModel, VMOutputs {

    //轮播图数据
    let banners = BehaviorRelay<[Banner]>(value: [])
    
    //VMOutputs协议属性
    let dataSource = BehaviorRelay<[InfoModel]>(value: [])
}

extension HomeViewModel: VMInputs {
    // inputs (VMInputs协议方法)
    func loadData(actionType: ScrollActionType) {
        switch actionType {
        case .refresh:
            refreshDataDeal()
        case .loadMore:
            loadMoreDataDeal()
        }
    }
    
    //刷新数据处理
    func refreshDataDeal() {
        //是否有缓存数据
        let hasCacheData = loadCachedHomeDataIfNeeded()
        //获取轮播图数据
        refreshBannerData()
        
        Single<([InfoModel], BaseModel<PageList<InfoModel>>)>.zip(
            topArticleData(),
            refresh(showLoading: !hasCacheData),
            resultSelector: { topInfos, normalPageModel in
                (topInfos, normalPageModel)
            }
        )
            .subscribe { event in
                // 无论成功失败，当前代码都会先停止下拉刷新
                self.refreshSubject.onNext(.stopRefresh)
                
                switch event {
                case .success(let tuple):
                    // 请求成功,隐藏错误视图
                    self.networkError.onNext(nil)
                    
                    // 拆开置顶文章和普通文章结果
                    let topInfos = tuple.0
                    let normalPageModel = tuple.1
                    
                    // 合并置顶文章和普通文章
                    if let normalInfos = normalPageModel.data?.datas {
                        self.dataSource.accept(topInfos + normalInfos)
                    }
                    
                    //没有更多数据
                    if let curPage = normalPageModel.data?.curPage,
                       let pageCount = normalPageModel.data?.pageCount {
                        /// 如果发现它们相等,说明是最后一个,改变footer的状态
                        if curPage == pageCount {
                            //显示无更多数据
                            self.refreshSubject.onNext(.showNoMoreData)
                        }
                    }
                case .failure(let error):
                    guard let moyaError = error as? MoyaError else { return }
                    
                    if self.dataSource.value.isEmpty {
                        self.networkError.onNext(moyaError)
                    }
                }
            }
            .disposed(by: disposeBag)
    }
    
    // 加载更多数据处理
    func loadMoreDataDeal() {
        loadMore()
            .subscribe { event in
                // 结束刷新
                self.refreshSubject.onNext(.stopLoadMore)
                
                switch event {
                case .success(let response):
                    guard let pageModel = response.data else {
                        // 接口成功返回但分页数据为空时，同样回退预增的页码。
                        self.loadMoreFailureResetPageNum()
                        return
                    }
                    
                    // 加载更多：旧数据 + 下一页数据
                    if let datas = pageModel.datas {
                        self.dataSource.accept(self.dataSource.value + datas)
                    }
                    
                    //判断是否没有更多数据
                    if pageModel.isNoMoreData {
                        self.refreshSubject.onNext(.showNoMoreData)
                    }
                case .failure:
                    //失败后需要回退,否则下次加载会跳过失败的那一页
                    self.loadMoreFailureResetPageNum()
                }
            }
            .disposed(by: disposeBag)
    }
    
}

// 网络请求
private extension HomeViewModel {
    
    // 下拉刷新
    func refresh(showLoading: Bool) -> Single<BaseModel<PageList<InfoModel>>> {
        resetPageNumAndFooterType()
        return requestData(page: pageNum, showLoading: showLoading)
    }
    
    // 上拉加载
    func loadMore() -> Single<BaseModel<PageList<InfoModel>>> {
        pageNum = pageNum + 1
        return requestData(page: pageNum, showLoading: false)
    }
    
    // 轮播图非关键模块
    func refreshBannerData() {
        bannerData()
            .subscribe { [weak self] items in
                NSLogDebug("轮播图数据",items)
                self?.banners.accept(items)
            }
            .disposed(by: disposeBag)
    }
    
    // 普通文章
    func requestData(page: Int, showLoading: Bool) -> Single<BaseModel<PageList<InfoModel>>> {
        homeProvider.rx.request(HomeService.normalArticle(page, showLoading: showLoading))
            .map(BaseModel<PageList<InfoModel>>.self)
    }
    
    // 置顶文章
    func topArticleData() -> Single<[InfoModel]> {
        homeProvider.rx.request(HomeService.topArticle)
            .map(BaseModel<[InfoModel]>.self)
            .map { $0.data ?? [] }
            .catchAndReturn([])
    }
    
    // 轮播图
    func bannerData() -> Single<[Banner]> {
        homeProvider.rx.request(HomeService.banner)
            .map(BaseModel<[Banner]>.self)
            .map { $0.data ?? [] }
            .catchAndReturn([])
    }
}

// 缓存数据
extension HomeViewModel {
    @discardableResult
    func loadCachedHomeDataIfNeeded() -> Bool {
        guard dataSource.value.isEmpty else { return true }
        
        // 获取正常文章缓存
        let normalTarget = HomeService.normalArticle(0, showLoading: false)
        guard let normalResponse = responseCachePlugin.cachedResponse(for: normalTarget),
              let normalModel = try? normalResponse.map(BaseModel<PageList<InfoModel>>.self),
              let normalInfos = normalModel.data?.datas else {
            return false
        }
        
        // 获取置顶文章缓存
        var topInfos: [InfoModel] = []
        if let topResponse = responseCachePlugin.cachedResponse(for: HomeService.topArticle),
           let topModel = try? topResponse.map(BaseModel<[InfoModel]>.self) {
            topInfos = topModel.data ?? []
        }
        
        // 同步数据
        let cachedInfos = topInfos + normalInfos
        guard !cachedInfos.isEmpty else { return false }
        dataSource.accept(cachedInfos)
        
        // 获取轮播图缓存
        if let bannerResponse = responseCachePlugin.cachedResponse(for: HomeService.banner),
           let bannerModel = try? bannerResponse.map(BaseModel<[Banner]>.self) {
            banners.accept(bannerModel.data ?? [])
        }
        
        return true
    }
}
