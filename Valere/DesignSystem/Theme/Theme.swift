//
//  Theme.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

enum Theme {
    enum Colors {
        static let backgroundPrimary = UIColor(hex: 0x0A0A0A)
        static let backgroundSecondary = UIColor(hex: 0x151515)
        static let backgroundTertiary = UIColor(hex: 0x202020)
        static let cardBackground = UIColor(hex: 0x1B1B1B)
        static let primaryText = UIColor(hex: 0xF5F5F5)
        static let secondaryText = UIColor(hex: 0xA1A1A1)
        static let disabledText = UIColor(hex: 0x6B6B6B)
        static let separator = UIColor(hex: 0x2C2C2C)
        static let primaryAccent = UIColor(hex: 0xC8A96B)
        static let primaryAccentPressed = UIColor(hex: 0xB69558)
        static let success = UIColor(hex: 0x4CAF50)
        static let warning = UIColor(hex: 0xFFB020)
        static let error = UIColor(hex: 0xE53935)
        static let xpProgress = UIColor(hex: 0x3B82F6)
        static let blackText = UIColor(hex: 0x0A0A0A)

        static let background = backgroundPrimary
        static let surface = backgroundSecondary
        static let elevatedSurface = backgroundTertiary
        static let mutedText = disabledText
        static let gold = primaryAccent
        static let goldSoft = primaryAccent
    }

    enum Typography {
        static let largeTitle = UIFont.valere(size: 34, weight: .bold)
        static let title1 = UIFont.valere(size: 30, weight: .bold)
        static let title2 = UIFont.valere(size: 24, weight: .bold)
        static let title3 = UIFont.valere(size: 20, weight: .medium)
        static let headline = UIFont.valere(size: 17, weight: .medium)
        static let body = UIFont.valere(size: 17, weight: .regular)
        static let bodySemibold = UIFont.valere(size: 17, weight: .medium)
        static let subheadline = UIFont.valere(size: 15, weight: .regular)
        static let caption = UIFont.valere(size: 13, weight: .regular)
        static let captionSemibold = UIFont.valere(size: 13, weight: .medium)
        static let small = UIFont.valere(size: 11, weight: .regular)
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
