import SnapKit
import UIKit

final class RegisterView: AccountBaseView {
    let confirmPasswordField = AccountBaseView.makeTextField(
        placeholder: "请再次输入密码",
        contentType: .newPassword,
        isSecure: true
    )

    override init(frame: CGRect) {
        super.init(frame: frame)
        actionButton.setTitle("注册", for: .normal)
        passwordField.textContentType = .newPassword
        confirmPasswordField.returnKeyType = .done
        formStackView.addArrangedSubview(confirmPasswordField)
        formStackView.addArrangedSubview(actionButton)
        confirmPasswordField.snp.makeConstraints { make in make.height.equalTo(44) }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
