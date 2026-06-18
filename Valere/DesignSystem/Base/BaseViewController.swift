//
//  BaseViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

class BaseViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        configureBaseAppearance()
        setupHierarchy()
        setupLayout()
        setupStyle()
        bindViewModel()
    }

    func setupHierarchy() {}

    func setupLayout() {}

    func setupStyle() {}

    func bindViewModel() {}

    private func configureBaseAppearance() {
        AppTheme.applyDarkMode(to: self)
    }
}
