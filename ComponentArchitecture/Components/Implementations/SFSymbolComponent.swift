import Foundation
import SwiftUI

struct SFSymbolComponent: Component {
    struct Data: ComponentData {
        var systemName: String
        var size: CGFloat
    }
    
    var data: Data
    
    struct Content: View {
        let data: Data
        
        @State var toggled: Bool = false
        
        var body: some View {
            Image(systemName: data.systemName)
                .font(.system(size: data.size))
                .foregroundColor(toggled ? .blue : .red)
                .onTapGesture {
                    toggled.toggle()
                }
        }
    }
    
    func make() -> some View {
        Content(data: data)
    }
}
