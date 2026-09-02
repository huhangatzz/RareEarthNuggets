//
//  BaseRootTableViewCell.swift
//  RareEarthNuggets
//
//  Created by huhang on 2025/8/28.
//

import UIKit
import RxSwift

// 根cell
class BaseRootTableViewCell: UITableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        configUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configUI() {}
}

// 使用模型 继承这个类的子类
class BaseRootGenericsCell<T>: BaseRootTableViewCell {
    // Cell 复用时模型可能尚未设置，使用可选值避免隐式解包崩溃。
    private(set) var model: T?

    final func configure(with model: T) {
        self.model = model
        setModel(model)
    }
    
    // 模型的set方法,数据驱动UI和逻辑更改
    func setModel(_ model: T) { }
}

// 在控制器中要使用cell里面的某个Rxlay,需要Cell继承这个类
class BaseRootDisposeBagCell: BaseRootTableViewCell {
    
    private(set) var disposeBag = DisposeBag()
    
    override func prepareForReuse() {
        super.prepareForReuse()
        disposeBag = DisposeBag()
    }
}
