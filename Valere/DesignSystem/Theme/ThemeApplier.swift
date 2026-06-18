//
//  ThemeApplier.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

enum ThemeApplier {
    static func apply() {
        let inlineNavigationAppearance = UINavigationBarAppearance()
        inlineNavigationAppearance.configureWithTransparentBackground()
        inlineNavigationAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        inlineNavigationAppearance.backgroundColor = AppColors.background.withAlphaComponent(0.82)
        inlineNavigationAppearance.shadowColor = .clear
        inlineNavigationAppearance.titleTextAttributes = [
            .foregroundColor: AppColors.primaryText,
            .font: AppTypography.headline
        ]
        inlineNavigationAppearance.largeTitleTextAttributes = [
            .foregroundColor: AppColors.primaryText,
            .font: AppTypography.largeTitle
        ]

        let largeTitleNavigationAppearance = UINavigationBarAppearance()
        largeTitleNavigationAppearance.configureWithTransparentBackground()
        largeTitleNavigationAppearance.backgroundColor = AppColors.background
        largeTitleNavigationAppearance.shadowColor = .clear
        largeTitleNavigationAppearance.titleTextAttributes = inlineNavigationAppearance.titleTextAttributes
        largeTitleNavigationAppearance.largeTitleTextAttributes = inlineNavigationAppearance.largeTitleTextAttributes

        UINavigationBar.appearance().standardAppearance = inlineNavigationAppearance
        UINavigationBar.appearance().compactAppearance = inlineNavigationAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = largeTitleNavigationAppearance
        UINavigationBar.appearance().tintColor = AppColors.primaryText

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
}
