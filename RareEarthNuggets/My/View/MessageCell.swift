//
//  MessageCell.swift
//  RxResearch
//
//  Created by huhang on 2025/8/21.
//

import UIKit
import RxSwift
import RxCocoa
import SnapKit

final class MessageCell: UITableViewCell {
    
    private var reuseDisposeBag = DisposeBag()

    private lazy var countLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.layer.masksToBounds = true
        label.layer.cornerRadius = 11
        label.textColor = .white
        label.backgroundColor = .red
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        reuseDisposeBag = DisposeBag()
        updateCount(0)
    }

    func bindCount<Count: ObservableType>(to count: Count) where Count.Element == Int {
        reuseDisposeBag = DisposeBag()
        count
            .distinctUntilChanged()
            .bind { [weak self] count in
                self?.updateCount(count)
            }
            .disposed(by: reuseDisposeBag)
    }

    private func updateCount(_ count: Int) {
        countLabel.text = count > 99 ? "99+" : count.toString
        countLabel.isHidden = !count.greaterThanZero
    }
}

extension MessageCell {
    private func setupUI() {
        contentView.addSubview(countLabel)
        countLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.width.height.equalTo(22)
            make.trailing.equalToSuperview().offset(-15)
        }
    }
}
