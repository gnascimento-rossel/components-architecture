import Foundation
import SwiftUI

protocol ComponentData: Hashable, Decodable {}
typealias ComponentKind = String

// Data driven self contained entities
protocol Component {
   associatedtype Data: ComponentData
   associatedtype ViewBody: View

   var data: Data { get }
   func make() -> ViewBody

   static var kind: ComponentKind { get }
   init(data: Data)
}

extension Component {
    static var kind: ComponentKind {
        String(describing: Self.self).replacingOccurrences(of: "Component", with: "").lowercased()
    }
}
