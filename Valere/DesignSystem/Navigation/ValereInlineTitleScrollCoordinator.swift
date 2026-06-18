//
//  ValereInlineTitleScrollCoordinator.swift
//  Valere
//
//  Created by Miyo Alpízar on 17/06/26.
//

import UIKit

final class ValereInlineTitleScrollCoordinator: NSObject, UIScrollViewDelegate {
    private weak var navigationItem: UINavigationItem?
    private let title: String
    private let revealOffset: CGFloat
    private var isInlineTitleVisible = false

    init(title: String, navigationItem: UINavigationItem, revealOffset: CGFloat = 32) {
        self.title = title
        self.navigationItem = navigationItem
        self.revealOffset = revealOffset
        super.init()
        navigationItem.title = ""
    }

    func attach(to scrollView: UIScrollView) {
        scrollView.delegate = self
        updateTitle(for: scrollView, animated: false)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        updateTitle(for: scrollView, animated: true)
    }

    private func updateTitle(for scrollView: UIScrollView, animated: Bool) {
        let shouldShowInlineTitle = scrollView.contentOffset.y > revealOffset
        guard shouldShowInlineTitle != isInlineTitleVisible else { return }

        isInlineTitleVisible = shouldShowInlineTitle
        let updates = { [weak self] in
            guard let self else { return }
            self.navigationItem?.title = shouldShowInlineTitle ? self.title : ""
        }

        if animated {
            UIView.transition(
                with: UIApplication.shared.activeKeyWindow ?? UIView(),
                duration: Theme.Animation.short,
                options: [.transitionCrossDissolve, .allowUserInteraction],
                animations: updates
            )
        } else {
            updates()
        }
    }
}

private extension UIApplication {
    var activeKeyWindow: UIWindow? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0.isKeyWindow }
    }
}
