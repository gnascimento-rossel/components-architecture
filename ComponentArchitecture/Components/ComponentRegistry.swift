import Foundation

extension Component {
    static func register(in registry: ComponentsRegistry) {
        registry.decoders[Self.kind] = { decoder in
            let data = try decoder.decode(Self.Data.self, forKey: .payload)
            return AnyComponent(Self.init(data: data))
        }
    }
}

/*
 The goal is: decode JSON like:
 { "kind": "text", "payload": { ... } }
 
 and based on "kind", pick the right decoder for the payload, producing an AnyComponent.
 */
class ComponentsRegistry {
    
    // receives the keyed decoding container (kind, payload) and return an AnyComponent
    typealias ComponentDecoder = (KeyedDecodingContainer<Container.CodingKeys>) throws -> AnyComponent
    
    var decoders: [ComponentKind: ComponentDecoder] = [:]
    
    struct Container: Decodable {
        enum CodingKeys: CodingKey {
            case kind
            case payload
        }
        
        struct ComponentNotFound: Error {
            var kind: ComponentKind
        }
        
        struct DecodersNotFound: Error {}
        
        // key to stash decoders into userInfo and access it during decoding time
        // will need to set it up like this "jsonDecoder.userInfo[Container.decodersKey] = registry.decoders"
        static let decodersKey = CodingUserInfoKey(rawValue: "ComponentDecoders")!
        
        let component: AnyComponent
        init(from decoder: any Decoder) throws {
            guard let decoders = decoder.userInfo[Self.decodersKey] as? [ComponentKind: ComponentDecoder] else {
                throw DecodersNotFound()
            }
            
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let kind = try container.decode(ComponentKind.self, forKey: .kind)
            
            guard let factory = decoders[kind] else {
                throw ComponentNotFound(kind: kind)
            }
            
            self.component = try factory(container)
        }
    }
    
    func decode(from data: Data) -> [AnyComponent] {
        do {
            let decoder = JSONDecoder()
            // Any json decoding will be able to access the decoders dictionary
            decoder.userInfo[Container.decodersKey] = self.decoders
            let containers = try decoder.decode([Container].self, from: data)
            return containers.map(\.component)
        } catch {
            print("Unable to decode containers: \(error)")
            return []
        }
    }
}
