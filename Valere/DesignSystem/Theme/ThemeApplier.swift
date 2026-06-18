//
//  ThemeApplier.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

enum ThemeApplier {
    static func apply() {
        // iOS 26's Liquid Glass nav bar renders any custom UINavigationBarAppearance in
        // front of the large title, hiding it. Leave the bar fully system-default on 26+.
        // https://dev.classmethod.jp/en/articles/ios26-navigationstack-large-title-hidden-bug/
        if #available(iOS 26.0, *) {
            UINavigationBar.appearance().tintColor = AppColors.primaryText
            UINavigationBar.appearance().prefersLargeTitles = true
        } else {
            let navigationAppearance = makeNavigationAppearance()

            UINavigationBar.appearance().standardAppearance = navigationAppearance
            UINavigationBar.appearance().compactAppearance = navigationAppearance
            UINavigationBar.appearance().scrollEdgeAppearance = navigationAppearance
            UINavigationBar.appearance().compactScrollEdgeAppearance = navigationAppearance
            UINavigationBar.appearance().titleTextAttributes = navigationAppearance.titleTextAttributes
            UINavigationBar.appearance().largeTitleTextAttributes = navigationAppearance.largeTitleTextAttributes
            UINavigationBar.appearance().tintColor = AppColors.primaryText
            UINavigationBar.appearance().prefersLargeTitles = true
            UINavigationBar.appearance().isTranslucent = true
        }

        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithTransparentBackground()
        tabBarAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        tabBarAppearance.backgroundColor = AppColors.elevatedBackground.withAlphaComponent(0.72)
        tabBarAppearance.shadowColor = UIColor.white.withAlphaComponent(0.10)
        tabBarAppearance.stackedLayoutAppearance.selected.iconColor = .white
        tabBarAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: AppColors.primaryText,
            .font: AppTypography.captionSemibold
        ]
        tabBarAppearance.stackedLayoutAppearance.normal.iconColor = AppColors.tertiaryText
        tabBarAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: AppColors.tertiaryText,
            .font: AppTypography.caption
        ]

        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        UITabBar.appearance().tintColor = .white
    }

    static func applyNavigationBarStyle(to navigationBar: UINavigationBar?) {
        guard let navigationBar else { return }

        // See apply() above re: iOS 26 large title bug.
        if #available(iOS 26.0, *) {
            navigationBar.tintColor = AppColors.primaryText
            return
        }

        let navigationAppearance = makeNavigationAppearance()
        navigationBar.standardAppearance = navigationAppearance
        navigationBar.compactAppearance = navigationAppearance
        navigationBar.scrollEdgeAppearance = navigationAppearance
        navigationBar.compactScrollEdgeAppearance = navigationAppearance
        navigationBar.titleTextAttributes = navigationAppearance.titleTextAttributes
        navigationBar.largeTitleTextAttributes = navigationAppearance.largeTitleTextAttributes
        navigationBar.tintColor = AppColors.primaryText
        navigationBar.isTranslucent = true
        navigationBar.isOpaque = true
    }

    /// Only called pre-iOS 26; see apply() above for why 26+ skips custom appearance entirely.
    private static func makeNavigationAppearance() -> UINavigationBarAppearance {
        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.configureWithDefaultBackground()
        navigationAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        navigationAppearance.backgroundColor = AppColors.background.withAlphaComponent(0.85)
        navigationAppearance.shadowColor = .clear
        navigationAppearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: AppTypography.headline
        ]
        navigationAppearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: AppTypography.largeTitle
        ]
        return navigationAppearance
    }
}
