//
//  BaseViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

class BaseViewController: UIViewController, UIGestureRecognizerDelegate {
    private lazy var keyboardDismissTapGesture: UITapGestureRecognizer = {
        let gesture = UITapGestureRecognizer(target: self, action: #selector(endEditingFromBackgroundTap))
        gesture.cancelsTouchesInView = false
        gesture.delegate = self
        return gesture
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        configureBaseAppearance()
        configureKeyboardDismissGesture()
        setupHierarchy()
        setupLayout()
        setupStyle()
        bindViewModel()
    }

    func setupHierarchy() {}

    func setupLayout() {}

    func setupStyle() {}

    func bindViewModel() {}

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        !(touch.view is UIControl)
    }

    private func configureBaseAppearance() {
        AppTheme.applyDarkMode(to: self)
    }

    private func configureKeyboardDismissGesture() {
        view.addGestureRecognizer(keyboardDismissTapGesture)
    }

    @objc private func endEditingFromBackgroundTap() {
        view.endEditing(true)
    }
}
