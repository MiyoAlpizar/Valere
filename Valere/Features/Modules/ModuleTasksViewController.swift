//
//  ModuleTasksViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ModuleTasksViewController: BaseViewController {
    var onTaskSelected: ((ModuleTask) -> Void)?
    var onTaskSummarySelected: ((ModuleTask) -> Void)?

    private let module: ValereModule
    private let viewModel: ModuleTasksViewModel
    private var presentation: ModuleTasksPresentation?
    private var missions: [MissionPresentation] = []
    private var isHandlingSelection = false

    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
    private let loadingView = ValereLoadingView()
    private let messageLabel = ValereBodyLabel()
    private let retryButton = ValereSecondaryButton(title: "Reintentar")

    init(module: ValereModule, viewModel: ModuleTasksViewModel) {
        self.module = module
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(collectionView)
        view.addSubview(loadingView)
        view.addSubview(messageLabel)
        view.addSubview(retryButton)
    }

    override func setupLayout() {
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            loadingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            messageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.Spacing.lg),
            messageLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.Spacing.lg),
            messageLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -Theme.Spacing.lg),

            retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: Theme.Spacing.md),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    override func setupStyle() {
        title = module.title
        navigationItem.largeTitleDisplayMode = .automatic
        view.backgroundColor = AppColors.background

        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .always
        collectionView.scrollIndicatorInsets = collectionView.contentInset
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(MissionCell.self, forCellWithReuseIdentifier: MissionCell.reuseIdentifier)
        collectionView.register(
            MissionModuleProgressHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: MissionModuleProgressHeaderView.reuseIdentifier
        )

        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        retryButton.isHidden = true
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        isHandlingSelection = false
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
    }

    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }

        retryButton.addTarget(self, action: #selector(didTapRetry), for: .touchUpInside)
        viewModel.loadTasks()
    }

    private func render(_ state: ModuleTasksViewState) {
        switch state {
        case .idle:
            showMessage(nil)
        case .loading:
            missions = []
            collectionView.reloadData()
            collectionView.isHidden = true
            retryButton.isHidden = true
            messageLabel.isHidden = true
            loadingView.startAnimating()
        case .loaded(let presentation):
            self.presentation = presentation
            missions = presentation.missions
            loadingView.stopAnimating()
            collectionView.isHidden = false
            showMessage(nil)
            renderHeader(presentation)
            collectionView.reloadData()
        case .error(let message):
            missions = []
            collectionView.reloadData()
            collectionView.isHidden = true
            loadingView.stopAnimating()
            showMessage(message)
            retryButton.isHidden = false
        }
    }

    private func renderHeader(_ presentation: ModuleTasksPresentation) {
        title = presentation.moduleTitle
    }

    private func showMessage(_ message: String?) {
        messageLabel.text = message
        messageLabel.isHidden = message == nil
        retryButton.isHidden = true
    }

    private func makeLayout() -> UICollectionViewCompositionalLayout {
        UICollectionViewCompositionalLayout { _, _ in
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .estimated(178)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .estimated(178)
            )
            let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 20
            section.contentInsets = NSDirectionalEdgeInsets(top: 18, leading: 24, bottom: 24, trailing: 24)
            let headerSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .estimated(162)
            )
            let header = NSCollectionLayoutBoundarySupplementaryItem(
                layoutSize: headerSize,
                elementKind: UICollectionView.elementKindSectionHeader,
                alignment: .top
            )
            section.boundarySupplementaryItems = [header]
            return section
        }
    }

    @objc private func didTapRetry() {
        viewModel.loadTasks()
    }

    func reloadTasks() {
        viewModel.loadTasks()
    }
}

extension ModuleTasksViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        missions.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MissionCell.reuseIdentifier,
            for: indexPath
        ) as? MissionCell else {
            return UICollectionViewCell()
        }

        cell.configure(with: missions[indexPath.item])
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }

        guard let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: MissionModuleProgressHeaderView.reuseIdentifier,
                for: indexPath
              ) as? MissionModuleProgressHeaderView else {
            fatalError("Expected MissionModuleProgressHeaderView")
        }

        if let presentation {
            header.configure(presentation)
        } else {
            header.prepareForReuse()
        }
        return header
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard !isHandlingSelection, missions.indices.contains(indexPath.item) else { return }

        let mission = missions[indexPath.item]
        switch mission.status {
        case .currentAvailable:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            isHandlingSelection = true
            onTaskSelected?(mission.task)
        case .completed:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            isHandlingSelection = true
            onTaskSummarySelected?(mission.task)
        case .locked:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            showLockedToast(mission.lockedMessage)
        }
    }

    private func showLockedToast(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            alert.dismiss(animated: true)
        }
    }
}

private final class MissionModuleProgressHeaderView: UICollectionReusableView {
    static let reuseIdentifier = "MissionModuleProgressHeaderView"

    private let stack = UIStackView()
    private let subtitleLabel = UILabel()
    private let contextBanner = MissionContextBannerView()
    private let weeklyProgressView = WeeklyProgressView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(_ presentation: ModuleTasksPresentation) {
        subtitleLabel.text = presentation.progressSubtitle
        contextBanner.configure(message: presentation.contextMessage, symbolName: presentation.contextSymbolName)
        weeklyProgressView.configure(presentation)
    }

    private func setup() {
        stack.axis = .vertical
        stack.spacing = 12

        subtitleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        subtitleLabel.textColor = AppColors.secondaryText

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(subtitleLabel)
        stack.addArrangedSubview(contextBanner)
        stack.addArrangedSubview(weeklyProgressView)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10)
        ])
    }
}

private final class MissionCell: UICollectionViewCell {
    static let reuseIdentifier = "MissionCell"

    private let cardView = UIView()
    private let topStack = UIStackView()
    private let dayLabel = UILabel()
    private let statusPill = MissionStatusPillView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let bottomStack = UIStackView()
    private let xpBadge = XPBadgeView()
    private let actionLabel = UILabel()
    private let lockedOverlay = LockedBlurOverlayView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.16, delay: 0, options: [.allowUserInteraction, .curveEaseOut]) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.98, y: 0.98) : .identity
            }
        }
    }

    func configure(with mission: MissionPresentation) {
        dayLabel.text = mission.dayText
        titleLabel.text = mission.title
        descriptionLabel.text = mission.description
        xpBadge.configure(text: mission.xpText, gradient: AppGradientPalette.randomGradient(seed: mission.title))
        actionLabel.text = mission.actionText
        statusPill.configure(status: mission.status)
        lockedOverlay.configure(message: mission.lockedMessage)
        lockedOverlay.isHidden = mission.status != .locked
        titleLabel.alpha = mission.status == .locked ? 0.18 : 1
        descriptionLabel.alpha = mission.status == .locked ? 0.12 : 1
        cardView.alpha = mission.status == .locked ? 0.72 : 1

        switch mission.status {
        case .completed:
            cardView.layer.borderColor = AppColors.success.withAlphaComponent(0.34).cgColor
            cardView.layer.shadowOpacity = 0.08
            actionLabel.textColor = AppColors.success
        case .currentAvailable:
            cardView.layer.borderColor = UIColor(hex: 0x8E83FF).withAlphaComponent(0.55).cgColor
            cardView.layer.shadowColor = UIColor(hex: 0x8E83FF).cgColor
            cardView.layer.shadowOpacity = 0.22
            cardView.layer.shadowRadius = 20
            actionLabel.textColor = UIColor(hex: 0x64D2FF)
        case .locked:
            cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.08).cgColor
            cardView.layer.shadowOpacity = 0.04
            actionLabel.textColor = AppColors.tertiaryText
        }
    }

    private func setup() {
        contentView.addSubview(cardView)
        cardView.addSubview(topStack)
        cardView.addSubview(titleLabel)
        cardView.addSubview(descriptionLabel)
        cardView.addSubview(bottomStack)
        cardView.addSubview(lockedOverlay)

        cardView.translatesAutoresizingMaskIntoConstraints = false
        topStack.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        bottomStack.translatesAutoresizingMaskIntoConstraints = false
        lockedOverlay.translatesAutoresizingMaskIntoConstraints = false

        cardView.backgroundColor = UIColor.white.withAlphaComponent(0.075)
        cardView.layer.cornerRadius = 28
        cardView.layer.cornerCurve = .continuous
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowRadius = 14
        cardView.layer.shadowOffset = CGSize(width: 0, height: 10)
        cardView.layer.shadowOpacity = 0.16

        topStack.axis = .horizontal
        topStack.alignment = .center
        topStack.distribution = .equalSpacing
        topStack.addArrangedSubview(dayLabel)
        topStack.addArrangedSubview(statusPill)

        dayLabel.font = .systemFont(ofSize: 14, weight: .bold)
        dayLabel.textColor = UIColor(hex: 0x8E83FF)

        titleLabel.font = .systemFont(ofSize: 23, weight: .bold)
        titleLabel.textColor = AppColors.primaryText
        titleLabel.numberOfLines = 2

        descriptionLabel.font = .systemFont(ofSize: 15, weight: .regular)
        descriptionLabel.textColor = AppColors.secondaryText
        descriptionLabel.numberOfLines = 2

        bottomStack.axis = .horizontal
        bottomStack.alignment = .center
        bottomStack.distribution = .equalSpacing
        bottomStack.addArrangedSubview(xpBadge)
        bottomStack.addArrangedSubview(actionLabel)

        actionLabel.font = .systemFont(ofSize: 14, weight: .bold)
        actionLabel.textAlignment = .right

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            cardView.heightAnchor.constraint(greaterThanOrEqualToConstant: 168),

            topStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 20),
            topStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            topStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),

            titleLabel.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 18),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),

            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            bottomStack.topAnchor.constraint(greaterThanOrEqualTo: descriptionLabel.bottomAnchor, constant: 18),
            bottomStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            bottomStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            bottomStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -20),

            lockedOverlay.topAnchor.constraint(equalTo: cardView.topAnchor),
            lockedOverlay.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            lockedOverlay.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            lockedOverlay.bottomAnchor.constraint(equalTo: cardView.bottomAnchor)
        ])
    }
}

private final class MissionStatusPillView: UIView {
    private let stack = UIStackView()
    private let imageView = UIImageView()
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(status: MissionStatus) {
        let configuration: (String, String, UIColor)
        switch status {
        case .completed:
            configuration = ("checkmark.circle.fill", "Completada", AppColors.success)
        case .currentAvailable:
            configuration = ("bolt.fill", "Disponible", UIColor(hex: 0x64D2FF))
        case .locked:
            configuration = ("lock.fill", "Bloqueada", AppColors.tertiaryText)
        }

        imageView.image = UIImage(systemName: configuration.0)
        label.text = configuration.1
        imageView.tintColor = configuration.2
        label.textColor = configuration.2
        backgroundColor = configuration.2.withAlphaComponent(0.14)
        layer.borderColor = configuration.2.withAlphaComponent(0.22).cgColor
    }

    private func setup() {
        layer.cornerRadius = 15
        layer.cornerCurve = .continuous
        layer.borderWidth = 1

        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 5
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10)

        imageView.contentMode = .scaleAspectFit
        label.font = .systemFont(ofSize: 12, weight: .bold)
        stack.addArrangedSubview(imageView)
        stack.addArrangedSubview(label)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 13),
            imageView.heightAnchor.constraint(equalToConstant: 13),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

private final class MissionContextBannerView: UIView {
    private let stack = UIStackView()
    private let imageView = UIImageView()
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(message: String, symbolName: String) {
        imageView.image = UIImage(systemName: symbolName)
        label.text = message
    }

    private func setup() {
        backgroundColor = UIColor(hex: 0x5E5CE6).withAlphaComponent(0.16)
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor(hex: 0x8E83FF).withAlphaComponent(0.18).cgColor

        imageView.tintColor = UIColor(hex: 0x8E83FF)
        imageView.contentMode = .scaleAspectFit

        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = AppColors.primaryText
        label.numberOfLines = 0

        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 10
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14)
        stack.addArrangedSubview(imageView)
        stack.addArrangedSubview(label)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 18),
            imageView.heightAnchor.constraint(equalToConstant: 18),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

private final class WeeklyProgressView: UIView {
    private let titleLabel = UILabel()
    private let countLabel = UILabel()
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private let dotsStack = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(_ presentation: ModuleTasksPresentation) {
        countLabel.text = "\(presentation.completedMissionsCount) de \(presentation.totalMissionsCount) misiones completadas"
        progressView.setProgress(presentation.progressFraction, animated: true)
        dotsStack.arrangedSubviews.forEach { view in
            dotsStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        (1...max(presentation.totalMissionsCount, 1)).forEach { day in
            let dot = UIView()
            dot.layer.cornerRadius = 5
            dot.layer.cornerCurve = .continuous
            if day <= presentation.completedMissionsCount {
                dot.backgroundColor = AppColors.success
            } else if day == presentation.currentMissionIndex {
                dot.backgroundColor = UIColor(hex: 0x8E83FF)
            } else {
                dot.backgroundColor = UIColor.white.withAlphaComponent(0.13)
            }
            dotsStack.addArrangedSubview(dot)
            dot.translatesAutoresizingMaskIntoConstraints = false
            dot.heightAnchor.constraint(equalToConstant: 10).isActive = true
        }
    }

    private func setup() {
        let headerStack = UIStackView()
        let rootStack = UIStackView()

        backgroundColor = UIColor.white.withAlphaComponent(0.075)
        layer.cornerRadius = 22
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor

        titleLabel.text = "Progreso semanal"
        titleLabel.font = .systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = AppColors.primaryText

        countLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        countLabel.textColor = AppColors.secondaryText
        countLabel.textAlignment = .right

        headerStack.axis = .horizontal
        headerStack.alignment = .firstBaseline
        headerStack.distribution = .equalSpacing
        headerStack.spacing = 12
        headerStack.addArrangedSubview(titleLabel)
        headerStack.addArrangedSubview(countLabel)

        progressView.trackTintColor = UIColor.white.withAlphaComponent(0.12)
        progressView.progressTintColor = UIColor(hex: 0x64D2FF)
        progressView.layer.cornerRadius = 4
        progressView.clipsToBounds = true

        dotsStack.axis = .horizontal
        dotsStack.spacing = 7
        dotsStack.distribution = .fillEqually

        rootStack.axis = .vertical
        rootStack.spacing = 14
        rootStack.isLayoutMarginsRelativeArrangement = true
        rootStack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 18, leading: 18, bottom: 18, trailing: 18)
        rootStack.addArrangedSubview(headerStack)
        rootStack.addArrangedSubview(progressView)
        rootStack.addArrangedSubview(dotsStack)

        addSubview(rootStack)
        rootStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            progressView.heightAnchor.constraint(equalToConstant: 8),
            rootStack.topAnchor.constraint(equalTo: topAnchor),
            rootStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            rootStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

private final class LockedBlurOverlayView: UIView {
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let overlayView = UIView()
    private let centerStack = UIStackView()
    private let lockView = UIImageView(image: UIImage(systemName: "lock.fill"))
    private let messageLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(message: String) {
        messageLabel.text = message
    }

    private func setup() {
        isUserInteractionEnabled = false
        clipsToBounds = true
        layer.cornerRadius = 28
        layer.cornerCurve = .continuous

        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.26)

        lockView.tintColor = .white.withAlphaComponent(0.82)
        lockView.contentMode = .scaleAspectFit

        messageLabel.font = .systemFont(ofSize: 14, weight: .bold)
        messageLabel.textColor = .white.withAlphaComponent(0.84)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 2

        centerStack.axis = .vertical
        centerStack.alignment = .center
        centerStack.spacing = 8
        centerStack.addArrangedSubview(lockView)
        centerStack.addArrangedSubview(messageLabel)

        addSubview(blurView)
        addSubview(overlayView)
        addSubview(centerStack)

        blurView.translatesAutoresizingMaskIntoConstraints = false
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        centerStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),

            overlayView.topAnchor.constraint(equalTo: topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: bottomAnchor),

            lockView.widthAnchor.constraint(equalToConstant: 22),
            lockView.heightAnchor.constraint(equalToConstant: 22),
            centerStack.centerXAnchor.constraint(equalTo: centerXAnchor),
            centerStack.centerYAnchor.constraint(equalTo: centerYAnchor),
            centerStack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 24),
            centerStack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -24)
        ])
    }
}

private final class XPBadgeView: UIView {
    private let gradientLayer = CAGradientLayer()
    private let label = UILabel()
    private var gradient: GradientOption = AppGradientPalette.options[0]

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        gradientLayer.cornerRadius = bounds.height / 2
    }

    override var intrinsicContentSize: CGSize {
        let size = label.intrinsicContentSize
        return CGSize(width: size.width + 24, height: 30)
    }

    func configure(text: String, gradient: GradientOption) {
        self.gradient = gradient
        label.text = text
        gradientLayer.colors = gradient.colors.map { $0.withAlphaComponent(0.92).cgColor }
        gradientLayer.startPoint = gradient.startPoint
        gradientLayer.endPoint = gradient.endPoint
        invalidateIntrinsicContentSize()
    }

    private func setup() {
        clipsToBounds = true
        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)

        gradientLayer.colors = gradient.colors.map { $0.withAlphaComponent(0.92).cgColor }
        gradientLayer.startPoint = gradient.startPoint
        gradientLayer.endPoint = gradient.endPoint
        layer.insertSublayer(gradientLayer, at: 0)

        label.font = AppTypography.captionSemibold
        label.textColor = .white
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.82

        addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            label.bottomAnchor.constraint(equalTo: bottomAnchor),
            heightAnchor.constraint(equalToConstant: 30)
        ])
    }
}
