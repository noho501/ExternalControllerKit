#if canImport(UIKit)
import Foundation

/// A host-defined value that can be attached to an action from the configuration screen.
public struct ExternalControllerActionOption: Hashable, Sendable {
    public let id: String
    public let title: String

    public init(id: String, title: String) {
        self.id = id
        self.title = title
    }
}

/// Describes an optional option picker shown next to an action's mapping.
///
/// When provided for an action, the configuration cell is split into two columns:
/// the first column selects an option, the second column shows and assigns the input mapping.
/// After an option is selected the screen starts listening for an input for that action.
public struct ExternalControllerActionOptionPicker {
    public var placeholder: String
    public var selectedOptionId: String?
    public var options: [ExternalControllerActionOption]
    /// Title of a menu item that clears the selection. `nil` hides the item.
    public var clearOptionTitle: String?
    /// Called on the main actor with the selected option id, or `nil` when cleared.
    public var onSelect: @MainActor (String?) -> Void

    public init(
        placeholder: String,
        selectedOptionId: String?,
        options: [ExternalControllerActionOption],
        clearOptionTitle: String? = nil,
        onSelect: @escaping @MainActor (String?) -> Void
    ) {
        self.placeholder = placeholder
        self.selectedOptionId = selectedOptionId
        self.options = options
        self.clearOptionTitle = clearOptionTitle
        self.onSelect = onSelect
    }
}
#endif
