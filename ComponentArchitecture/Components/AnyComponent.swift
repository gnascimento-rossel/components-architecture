import Foundation
import SwiftUI

/// Conform to Identifiable to make it work with SwiftUI more easily.
/// Used a type eraser for Component
struct AnyComponent: Identifiable {
    private let component: any Component
    var id: UUID = .init()
    let kind: ComponentKind
    private let _make: () -> AnyView
    
    init<ComponentType>(_ component: ComponentType) where ComponentType: Component {
        self.component = component
        self.kind = ComponentType.kind
        self._make = {
            AnyView(component.make())
        }
    }
    
    var contentView: AnyView {
        _make()
    }
}
