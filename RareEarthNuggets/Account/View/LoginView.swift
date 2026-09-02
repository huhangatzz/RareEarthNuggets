import SnapKit
import UIKit

final class LoginView: AccountBaseView {
    let registerButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("还没有账号？立即注册", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 15)
        button.contentHorizontalAlignment = .right
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        actionButton.setTitle("登录", for: .normal)
        passwordField.returnKeyType = .done
        formStackView.addArrangedSubview(registerButton)
        formStackView.setCustomSpacing(20, after: registerButton)
        formStackView.addArrangedSubview(actionButton)
        registerButton.snp.makeConstraints { make in make.height.equalTo(28) }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
