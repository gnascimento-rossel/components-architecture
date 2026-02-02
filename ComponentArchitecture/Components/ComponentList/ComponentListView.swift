import Foundation
import SwiftUI

struct ComponentListView: View {
    
    var model: ComponentListModel
    
    var body: some View {
        List {
            ForEach(model.components) { component in
                component.contentView
            }
        }
    }
}

#Preview {
    ComponentListView(model: .init())
}
