import Foundation
import SwiftUI

struct TextComponent: Component {
    struct Data: ComponentData {
        var text: String
        var fontSize: CGFloat
    }
    
    var data: Data
    init(data: Data) {
        self.data = data
    }
    
    func make() -> some View {
        Text(data.text)
            .font(.system(size: data.fontSize))
    }
}
