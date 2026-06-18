//
//  Theme.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

enum Theme {
    enum Colors {
        static let backgroundPrimary = AppColors.background
        static let backgroundSecondary = AppColors.elevatedBackground
        static let backgroundTertiary = AppColors.secondaryBackground
        static let cardBackground = AppColors.elevatedBackground
        static let primaryText = AppColors.primaryText
        static let secondaryText = AppColors.secondaryText
        static let disabledText = AppColors.tertiaryText
        static let separator = AppColors.separator
        static let primaryAccent = UIColor(hex: 0x0A84FF)
        static let primaryAccentPressed = UIColor(hex: 0x0066CC)
        static let success = AppColors.success
        static let warning = AppColors.warning
        static let error = AppColors.error
        static let xpProgress = UIColor(hex: 0x64D2FF)
        static let blackText = UIColor(hex: 0x050506)

        static let background = backgroundPrimary
        static let surface = backgroundSecondary
        static let elevatedSurface = backgroundTertiary
        static let mutedText = disabledText
        static let gold = primaryAccent
        static let goldSoft = primaryAccent
    }

    enum Typography {
        static let largeTitle = AppTypography.largeTitle
        static let title1 = AppTypography.title1
        static let title2 = AppTypography.title2
        static let title3 = AppTypography.title3
        static let headline = AppTypography.headline
        static let body = AppTypography.body
        static let bodySemibold = UIFont.systemFont(ofSize: 17, weight: .semibold)
        static let subheadline = AppTypography.subheadline
        static let caption = AppTypography.caption
        static let captionSemibold = AppTypography.captionSemibold
        static let small = UIFont.systemFont(ofSize: 11, weight: .regular)
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    enum Radius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 20
        static let pill: CGFloat = 999

        static let sm = small
        static let md = medium
        static let lg = large
    }

    enum Shadows {
        static func subtle(on layer: CALayer) {
            layer.shadowColor = UIColor.black.cgColor
            layer.shadowOpacity = 0.18
            layer.shadowRadius = 10
            layer.shadowOffset = CGSize(width: 0, height: 6)
        }
    }

    enum Animation {
        static let short: TimeInterval = 0.2
        static let medium: TimeInterval = 0.35
        static let long: TimeInterval = 0.5

        static let springDamping: CGFloat = 0.86
        static let springVelocity: CGFloat = 0.45
    }
}
