import SnapKit
import UIKit

class AccountBaseView: UIView {
    let usernameField = AccountBaseView.makeTextField(placeholder: "请输入用户名", contentType: .username)
    let passwordField = AccountBaseView.makeTextField(placeholder: "请输入密码", contentType: .password, isSecure: true)

    let actionButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(UIColor.white.withAlphaComponent(0.7), for: .disabled)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.layer.cornerRadius = 22
        button.clipsToBounds = true
        button.isEnabled = false
        button.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.45)
        return button
    }()

    let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()

    let formStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupBaseView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setActionEnabled(_ isEnabled: Bool) {
        actionButton.isEnabled = isEnabled
        actionButton.backgroundColor = isEnabled
            ? .systemBlue
            : UIColor.systemBlue.withAlphaComponent(0.45)
    }

    func setLoading(_ isLoading: Bool) {
        isLoading ? activityIndicator.startAnimating() : activityIndicator.stopAnimating()
    }

    static func makeTextField(
        placeholder: String,
        contentType: UITextContentType? = nil,
        isSecure: Bool = false
    ) -> UITextField {
        let field = UITextField()
        field.backgroundColor = .secondarySystemBackground
        field.layer.borderWidth = 0.5
        field.layer.borderColor = UIColor.separator.cgColor
        field.layer.cornerRadius = 22
        field.clipsToBounds = true
        field.font = .systemFont(ofSize: 15)
        field.textColor = .label
        field.tintColor = .systemBlue
        field.clearButtonMode = .whileEditing
        field.autocorrectionType = .no
        field.autocapitalizationType = .none
        field.textContentType = contentType
        field.isSecureTextEntry = isSecure
        field.returnKeyType = .next
        field.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor.placeholderText]
        )
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        field.leftViewMode = .always
        return field
    }
}

private extension AccountBaseView {
    func setupBaseView() {
        backgroundColor = .defaultBackgroundColor
        addSubview(formStackView)
        formStackView.addArrangedSubview(usernameField)
        formStackView.addArrangedSubview(passwordField)
        formStackView.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide).offset(24)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        [usernameField, passwordField, actionButton].forEach {
            $0.snp.makeConstraints { make in make.height.equalTo(44) }
        }
        actionButton.addSubview(activityIndicator)
        activityIndicator.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(20)
        }
    }
}
