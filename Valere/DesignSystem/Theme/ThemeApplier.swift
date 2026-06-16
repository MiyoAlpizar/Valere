//
//  ThemeApplier.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

enum ThemeApplier {
    static func apply() {
        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.configureWithOpaqueBackground()
        navigationAppearance.backgroundColor = Theme.Colors.backgroundPrimary
        navigationAppearance.shadowColor = .clear
        navigationAppearance.titleTextAttributes = [
            .foregroundColor: Theme.Colors.primaryText,
            .font: Theme.Typography.headline
        ]
        navigationAppearance.largeTitleTextAttributes = [
            .foregroundColor: Theme.Colors.primaryText,
            .font: Theme.Typography.largeTitle
        ]

        UINavigationBar.appearance().standardAppearance = navigationAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationAppearance
        UINavigationBar.appearance().compactAppearance = navigationAppearance
        UINavigationBar.appearance().tintColor = Theme.Colors.primaryAccent

        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = Theme.Colors.backgroundSecondary
        tabBarAppearance.shadowColor = Theme.Colors.separator
        tabBarAppearance.stackedLayoutAppearance.selected.iconColor = Theme.Colors.primaryAccent
        tabBarAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: Theme.Colors.primaryAccent,
            .font: Theme.Typography.captionSemibold
        ]
        tabBarAppearance.stackedLayoutAppearance.normal.iconColor = Theme.Colors.disabledText
        tabBarAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: Theme.Colors.disabledText,
            .font: Theme.Typography.caption
        ]

        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        UITabBar.appearance().tintColor = Theme.Colors.primaryAccent
    }
}
