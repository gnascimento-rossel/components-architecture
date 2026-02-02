# ComponentArchitecture

A small SwiftUI app that demonstrates a **data-driven component system**. The UI is composed by decoding a JSON array of component payloads, mapping each payload to a registered component type, and rendering the resulting views.

This repository is heavily inspired by Krzysztof Zabłocki, who previously worked at The New York Times, Headspace, and Arc. In his course and online blog, he explains how he developed this component-based architecture for different news companies, including the NYT. 

Helpful resources can be found here:
- https://merowing.info/posts/swifty-stack/
- https://medium.com/airbnb-engineering/a-deep-dive-into-airbnbs-server-driven-ui-system-842244c5f5

## Architecture overview

- **Component protocol** (`ComponentArchitecture/Components/Component.swift`)
  - Declares a `Data` payload (`Decodable + Hashable`) and a `make()` method that builds a `View`.
  - Provides a default `kind` string derived from the type name (e.g. `TextComponent` -> `"text"`).
- **Component registry** (`ComponentArchitecture/Components/ComponentRegistry.swift`)
  - Holds a dictionary of decoders keyed by `kind`.
  - During decoding, uses `kind` to choose the correct payload decoder and wraps the concrete component in a type eraser.
- **Type erasure** (`ComponentArchitecture/Components/AnyComponent.swift`)
  - Wraps any `Component` and exposes a single `AnyView` for SwiftUI rendering.
- **List feature** (`ComponentArchitecture/Components/ComponentList/*`)
  - `ComponentListModel` registers available components, watches the JSON file, and decodes it into `[AnyComponent]`.
  - `ComponentListView` renders the list via `ForEach`.

## Data flow

1. **Local JSON change** is live detected by `KZFileWatchers`.
2. `ComponentListModel` decodes the file with `ComponentsRegistry`.
3. The registry reads each object's `kind`, picks the matching decoder, and builds an `AnyComponent`.
4. `ComponentListView` renders `component.contentView` for each entry.

```
components.json -> FileWatcher -> ComponentsRegistry.decode -> [AnyComponent] -> SwiftUI List
```

## JSON schema

Each entry is a small object with a `kind` and a `payload`:

```json
{
  "kind": "text",
  "payload": {
    "text": "Hello, world!",
    "fontSize": 16
  }
}
```

Current sample file: `ComponentArchitecture/Components/components.json`.

## Dependencies

- **KZFileWatchers** (Swift Package)
  - Used to live-reload the JSON file on disk
  - Declared in `ComponentArchitecture.xcodeproj`

## Adding a new component

1. Create a new type that conforms to `Component`.
2. Add it to the registry in `ComponentArchitecture/Components/ComponentList/ComponentListModel.swift`.
3. Add a matching JSON entry in `components.json`.

Example:

```swift
struct BadgeComponent: Component {
    struct Data: ComponentData {
        var title: String
        var colorHex: String
    }

    var data: Data

    func make() -> some View {
        Text(data.title)
            .padding(6)
            .background(Color.red)
            .cornerRadius(6)
    }
}
```

Register:

```swift
BadgeComponent.register(in: registry)
```

JSON:

```json
{
  "kind": "badge",
  "payload": { "title": "New", "colorHex": "#FF4D4D" }
}
```
