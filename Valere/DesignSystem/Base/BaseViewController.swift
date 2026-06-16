//
//  BaseViewController.swift
//  Valere
//
//  Created by Codex on 16/06/26.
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
        overrideUserInterfaceStyle = .dark
        view.backgroundColor = Theme.Colors.backgroundPrimary
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .automatic
    }
}
