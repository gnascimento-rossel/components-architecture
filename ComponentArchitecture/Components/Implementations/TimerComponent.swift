import Foundation
import SwiftUI

struct TimerComponent: Component {
    struct Data: ComponentData {
        var date: Date
    }
    
    var data: Data
    init(data: Data) {
        self.data = data
    }
    
    func make() -> some View {
        Text(data.date, style: .relative)
    }
}

