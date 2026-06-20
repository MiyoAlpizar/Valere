//
//  AuthFormTextField.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import UIKit

final class AuthFormTextField: UITextField {
    private let horizontalInset: CGFloat = 16
    private let iconWidth: CGFloat = 50
    private let rightInset: CGFloat = 32
    private var hasLeadingIcon = false
    private var passwordToggleButton: UIButton?

    init(
        placeholder: String,
        keyboardType: UIKeyboardType = .default,
        isSecure: Bool = false,
        symbolName: String? = nil,
        tintColor: UIColor = UIColor(hex: 0x8E8CFF)
    ) {
        super.init(frame: .zero)
        self.placeholder = placeholder
        self.keyboardType = keyboardType
        self.isSecureTextEntry = isSecure
        if let symbolName {
            configureLeadingIcon(symbolName: symbolName, tintColor: tintColor)
        }
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        inputRect(for: bounds)
    }

    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        inputRect(for: bounds)
    }

    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        inputRect(for: bounds)
    }

    override func leftViewRect(forBounds bounds: CGRect) -> CGRect {
        CGRect(x: 0, y: 0, width: iconWidth, height: bounds.height)
    }

    override func rightViewRect(forBounds bounds: CGRect) -> CGRect {
        CGRect(x: bounds.width - 58, y: 0, width: 48, height: bounds.height)
    }

    private func configure() {
        translatesAutoresizingMaskIntoConstraints = false
        autocapitalizationType = .none
        autocorrectionType = .no
        textContentType = .oneTimeCode
        backgroundColor = Theme.Colors.backgroundSecondary
        textColor = Theme.Colors.primaryText
        tintColor = Theme.Colors.primaryAccent
        font = UIFont.systemFont(ofSize: 17, weight: .medium)
        layer.cornerRadius = 20
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        heightAnchor.constraint(equalToConstant: 60).isActive = true

        attributedPlaceholder = NSAttributedString(
            string: placeholder ?? "",
            attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.56)]
        )

        if isSecureTextEntry {
            configurePasswordToggle()
        }
    }

    private func configureLeadingIcon(symbolName: String, tintColor: UIColor) {
        hasLeadingIcon = true
        let container = UIView(frame: CGRect(x: 0, y: 0, width: iconWidth, height: 54))
        let imageView = UIImageView(image: UIImage(systemName: symbolName))
        container.isUserInteractionEnabled = false
        imageView.tintColor = tintColor
        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)
        imageView.frame = CGRect(x: 18, y: 19, width: 20, height: 20)
        container.addSubview(imageView)

        leftView = container
        leftViewMode = .always
    }

    private func inputRect(for bounds: CGRect) -> CGRect {
        let leftInset = hasLeadingIcon ? iconWidth + Theme.Spacing.xs : horizontalInset
        let rightPadding = passwordToggleButton == nil ? rightInset : 52
        return bounds.inset(by: UIEdgeInsets(top: 0, left: leftInset, bottom: 0, right: rightPadding))
    }

    private func configurePasswordToggle() {
        let button = UIButton(type: .system)
        button.tintColor = UIColor.white.withAlphaComponent(0.50)
        button.setImage(UIImage(systemName: "eye"), for: .normal)
        button.setPreferredSymbolConfiguration(
            UIImage.SymbolConfiguration(pointSize: 17, weight: .medium),
            forImageIn: .normal
        )
        button.addTarget(self, action: #selector(didTapPasswordToggle), for: .touchUpInside)
        button.frame = CGRect(x: 0, y: 0, width: 48, height: 60)
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.imageEdgeInsets = .zero

        rightView = button
        rightViewMode = .always
        passwordToggleButton = button
    }

    @objc private func didTapPasswordToggle() {
        isSecureTextEntry.toggle()
        let symbolName = isSecureTextEntry ? "eye" : "eye.slash"
        passwordToggleButton?.setImage(UIImage(systemName: symbolName), for: .normal)
    }
}
