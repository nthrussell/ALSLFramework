# ``ALSLFramework``

Created by: Minhajul Arafin Russel
email: rredxx@icloud.com

# Overview

The ``ALSLFramework`` is an offline-first shopping list framework that can be integrated into any iOS app.


#Build and Run Instructions
1. Open the ALSLFramework project in Xcode.
2. Press ⌘ + B to build the project.
3. After a successful build, navigate to:
   - Product → Show Build Folder in Finder → Build → Products → Debug-iphonesimulator → ALSLFramework.framework
4. Drag and drop ALSLFramework.framework into your host app.


#Integration Steps in Host App
1. Go to your host app's target → General.
2. Under (Frameworks, Libraries, and Embedded Content), verify that ALSLFramework is listed.
3. Change the Embed setting to "Embed & Sign" (mandatory, otherwise the framework won’t be accessible)


#Usage
The framework provides a UIViewController via the Factory Pattern:
let vc = ShoppingListFactory.makeViewController() as! UIViewController


##List of AI Tools Used
DeepSeek: Assisted in generating UI components, calculations, and writing quick tests.


#Architecture Decisions
MVVM (Model-View-ViewModel) was chosen for its:
 - Clear separation of concerns.
 - Proven scalability in large-scale enterprise apps.
 - Simplicity compared to alternatives like VIPER, VIP, or MVI.

#Rejected Alternatives

VIPER:
 - Good separation of concerns.
 - Too many files to maintain; steep learning curve.
 - Challenging for beginner/intermediate developers.

TCA (The Composable Architecture):
 - Still relatively new and not as battle-tested.
 - Reliance on third-party libraries (not preferred).
