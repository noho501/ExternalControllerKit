#if canImport(UIKit)
import UIKit

final class ActionMappingCell: UICollectionViewCell {

    static let reuseIdentifier = "ActionMappingCell"

    private let titleLabel = UILabel()
    private let detailLabel = UILabel()
    private let spacer = UIView()
    private let optionButton = UIButton(type: .system)
    private let stack = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.backgroundColor = .secondarySystemBackground
        contentView.layer.cornerRadius = 12
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor.separator.cgColor

        titleLabel.font = .preferredFont(forTextStyle: .body)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        // Long titles wrap to a second line (and shrink slightly) instead of pushing the mapping label out.
        titleLabel.numberOfLines = 2
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.8

        detailLabel.font = .preferredFont(forTextStyle: .body)
        detailLabel.adjustsFontForContentSizeCategory = true
        detailLabel.textColor = .secondaryLabel
        detailLabel.textAlignment = .right
        detailLabel.numberOfLines = 1
        detailLabel.lineBreakMode = .byTruncatingMiddle

        // The mapping label keeps its full width; the title gives up space first.
        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        detailLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        detailLabel.setContentHuggingPriority(.required, for: .horizontal)

        spacer.setContentHuggingPriority(UILayoutPriority(1), for: .horizontal)
        spacer.setContentCompressionResistancePriority(UILayoutPriority(1), for: .horizontal)

        configureOptionButton()

        [optionButton, titleLabel, spacer, detailLabel].forEach(stack.addArrangedSubview)

        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            // Cap the mapping label so an unusually long mapping can't hide the title entirely.
            detailLabel.widthAnchor.constraint(lessThanOrEqualTo: stack.widthAnchor, multiplier: 0.5)
        ])

        applyLayout(hasOptionPicker: false)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        optionButton.menu = nil
        applyLayout(hasOptionPicker: false)
    }

    func configure(
        title: String,
        detail: String,
        listeningText: String?,
        isListening: Bool,
        optionPicker: ExternalControllerActionOptionPicker? = nil,
        onSelectOption: (@MainActor (String?) -> Void)? = nil
    ) {

        titleLabel.text = title

        if let optionPicker {
            configureOptionButton(title: title, picker: optionPicker, onSelectOption: onSelectOption)
        } else {
            optionButton.menu = nil
        }
        applyLayout(hasOptionPicker: optionPicker != nil)

        if isListening {
            detailLabel.text = listeningText
            detailLabel.textColor = .systemBlue
            contentView.layer.borderColor = UIColor.systemBlue.cgColor
        } else {
            detailLabel.text = detail
            detailLabel.textColor = detail == "Unmapped"
                ? .tertiaryLabel
                : .secondaryLabel
            contentView.layer.borderColor = UIColor.separator.cgColor
        }
    }

    private func configureOptionButton() {
        var configuration = UIButton.Configuration.gray()
        configuration.image = UIImage(systemName: "chevron.up.chevron.down")
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(textStyle: .caption1)
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 6
        configuration.titleLineBreakMode = .byTruncatingTail
        configuration.subtitleLineBreakMode = .byTruncatingTail
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 4, leading: 10, bottom: 4, trailing: 10)
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = .preferredFont(forTextStyle: .subheadline)
            return attributes
        }
        configuration.subtitleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = .preferredFont(forTextStyle: .caption2)
            return attributes
        }
        optionButton.configuration = configuration
        optionButton.showsMenuAsPrimaryAction = true
        optionButton.contentHorizontalAlignment = .leading
        optionButton.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    }

    private func configureOptionButton(
        title: String,
        picker: ExternalControllerActionOptionPicker,
        onSelectOption: (@MainActor (String?) -> Void)?
    ) {
        let selectedTitle = picker.options.first { $0.id == picker.selectedOptionId }?.title
        var configuration = optionButton.configuration
        configuration?.title = selectedTitle ?? picker.placeholder
        configuration?.subtitle = title
        configuration?.baseForegroundColor = selectedTitle == nil ? .secondaryLabel : .label
        optionButton.configuration = configuration
        optionButton.accessibilityLabel = title
        optionButton.accessibilityValue = selectedTitle ?? picker.placeholder

        var children: [UIMenuElement] = picker.options.map { option in
            UIAction(title: option.title, state: option.id == picker.selectedOptionId ? .on : .off) { _ in
                onSelectOption?(option.id)
            }
        }
        if let clearTitle = picker.clearOptionTitle, picker.selectedOptionId != nil {
            let clearAction = UIAction(title: clearTitle, image: UIImage(systemName: "xmark.circle"), attributes: .destructive) { _ in
                onSelectOption?(nil)
            }
            children.append(UIMenu(options: .displayInline, children: [clearAction]))
        }
        optionButton.menu = UIMenu(title: title, children: children)
    }

    /// Option-picker cells use two equal columns: option selection and input mapping.
    private func applyLayout(hasOptionPicker: Bool) {
        optionButton.isHidden = !hasOptionPicker
        titleLabel.isHidden = hasOptionPicker
        spacer.isHidden = hasOptionPicker
        stack.distribution = hasOptionPicker ? .fillEqually : .fill
    }
}
#endif
