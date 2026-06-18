//
//  ValereLabel.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

class ValereLabel: UILabel {
    init(text: String? = nil) {
        super.init(frame: .zero)
        self.text = text
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure() {
        numberOfLines = 0
        adjustsFontForContentSizeCategory = true
    }
}
