import Foundation
import SwiftUI
import KZFileWatchers

@Observable
class ComponentListModel {
    var components = [AnyComponent]()
    private var registry: ComponentsRegistry = .init()
    
    @ObservationIgnored
    lazy var fileWatcher: FileWatcher.Local = {
        var codePath = #file.components(separatedBy: "/")
        codePath.removeLast(2)
        let json = codePath.joined(separator: "/") + "/components.json"
        return .init(path: json)
    }()
    
    init(components: [AnyComponent] = [AnyComponent]()) {
        TextComponent.register(in: registry)
        TimerComponent.register(in: registry)
        SFSymbolComponent.register(in: registry)
  
        // Observe local file in live
        try! fileWatcher.start { status in
            switch status {
            case .noChanges:
                break
            case .updated(let data):
                self.components = self.registry.decode(from: data)
            }
        }
    }
}
