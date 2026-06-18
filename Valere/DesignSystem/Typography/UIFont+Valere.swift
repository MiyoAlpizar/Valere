//
//  UIFont+Valere.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

extension UIFont {
    enum ValereFontWeight {
        case regular
        case medium
        case bold
        case black

        var satoshiNames: [String] {
            switch self {
            case .regular:
                return ["Satoshi-Regular", "Satoshi Regular"]
            case .medium:
                return ["Satoshi-Medium", "Satoshi Medium"]
            case .bold:
                return ["Satoshi-Bold", "Satoshi Bold"]
            case .black:
                return ["Satoshi-Black", "Satoshi Black"]
            }
        }

        var fallbackWeight: UIFont.Weight {
            switch self {
            case .regular:
                return .regular
            case .medium:
                return .medium
            case .bold:
                return .bold
            case .black:
                return .black
            }
        }
    }

    static func valere(size: CGFloat, weight: ValereFontWeight) -> UIFont {
        for fontName in weight.satoshiNames {
            if let font = UIFont(name: fontName, size: size) {
                return font
            }
        }

        return .systemFont(ofSize: size, weight: weight.fallbackWeight)
    }
}
