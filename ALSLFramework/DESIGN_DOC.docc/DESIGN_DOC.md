# ``ALSLFramework``


# Overview

The framework’s UI is built with UIKit (not SwiftUI) for the following reasons:

 - Company Alignment: Assumed compatibility with the existing UIKit-based codebase.
 - Long-term Stability: UIKit is battle-tested for production apps with complex UIs.
 - Broader iOS Version Support: Runs on iOS 12+ (SwiftUI requires iOS 13+).
 - With the introduction of @Observable in iOS 26, UIKit has gained native support for reactivity


#UIKit Implementation Approach

### Programmatic UI (No Storyboards)
 - Better version control: Avoids opaque XML conflicts in storyboards.
 - Dynamic UI: Enables conditional layout logic (e.g., device-specific constraints).
 - Reusability: Views can be shared across projects without IB dependency.

### Separation of View and Controller
 - UIView: Handle pure layout/rendering (e.g., ShoppingListItemView).
 - UIViewController: Manages business logic and coordination.
 - Isolated unit testing (e.g., mock UIView for snapshot tests).
 - Clearer ownership (no massive view controllers).


