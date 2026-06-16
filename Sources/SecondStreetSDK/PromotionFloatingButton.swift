import UIKit

// MARK: - PromotionFloatingButton

internal class PromotionFloatingButton: UIView {

    // MARK: - Properties

    var onTap: (() -> Void)?

    private let iconLabel  = UILabel()
    private let textLabel  = UILabel()
    private let stackView  = UIStackView()
    private let button     = UIButton(type: .custom)

    // MARK: - Init

    init(icon: String, label: String?, buttonColor: UIColor?) {
        super.init(frame: .zero)
        setupStack(icon: icon, label: label, color: buttonColor ?? .systemBlue)
        setupShadow()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Setup

    private func setupStack(icon: String, label: String?, color: UIColor) {
        // FAB circle
        iconLabel.text      = icon
        iconLabel.font      = .systemFont(ofSize: 26)
        iconLabel.textAlignment = .center
        iconLabel.backgroundColor = color
        iconLabel.layer.cornerRadius = 28
        iconLabel.layer.masksToBounds = true
        iconLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            iconLabel.widthAnchor.constraint(equalToConstant: 56),
            iconLabel.heightAnchor.constraint(equalToConstant: 56)
        ])

        // Stack: icon + optional label below
        stackView.axis      = .vertical
        stackView.alignment = .center
        stackView.spacing   = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.addArrangedSubview(iconLabel)

        if let label = label {
            textLabel.text      = label
            textLabel.font      = .systemFont(ofSize: 11, weight: .medium)
            textLabel.textColor = .secondaryLabel
            stackView.addArrangedSubview(textLabel)
        }

        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])

        // Tap gesture
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)
    }

    private func setupShadow() {
        iconLabel.layer.shadowColor   = UIColor.black.cgColor
        iconLabel.layer.shadowOffset  = CGSize(width: 0, height: 4)
        iconLabel.layer.shadowOpacity = 0.2
        iconLabel.layer.shadowRadius  = 8
    }

    // MARK: - Actions

    @objc private func handleTap() {
        // Bounce animation
        UIView.animate(
            withDuration: 0.1,
            animations: { self.iconLabel.transform = CGAffineTransform(scaleX: 0.9, y: 0.9) },
            completion: { _ in
                UIView.animate(withDuration: 0.1) {
                    self.iconLabel.transform = .identity
                }
            }
        )
        onTap?()
    }
}
