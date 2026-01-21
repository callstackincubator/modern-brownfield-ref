# Integrating modern-brownfield-ref into existing or new react-native app and native apps

This document provides a step-by-step guide how to integrate modern-brownfield-ref into React Native project and native apps.

- [iOS Integration](#ios-integration)
  - [1. Building Framework](#1-building-framework)
    - [1.1 New Framework](#11-new-framework)
    - [1.2 Setting up framework](#12-setting-up-framework)
    - [1.3 Framework files](#13-framework-files)
    - [1.4 Update podfile](#14-update-podfile)
    - [1.5 Building Framework](#15-building-framework)
  - [2. Integrating Framework](#2-integrating-framework)
    - [2.1 Create new iOS app](#21-create-new-ios-app)
    - [2.2 Integrating your framework files](#22-integrating-your-framework-files)
    - [2.3 Using your framework](#23-using-your-framework)
    - [2.4 Running your iOS app](#24-running-your-ios-app)
  - [3. Troubleshooting](#3-troubleshooting)
- [Android Integration](#android-integration)

# iOS Integration

## 1. Building Framework
### 1.1 New Framework
1. Open your react native project in xcode
2. Create new target `File > New > Target`
![new target](./resources/ios/integration-1.1.1.png)
3. Choose `iOS > Framework` from the list
![framework](./resources/ios/integration-1.1.3.png)
4. Create unque name for your framework, later mentioned as `<FrameworkName>` - (we use `ReactBrownfield`)
5. Right-click on `<FrameworkName>` folder and select `Convert to group`
![convert to group](./resources/ios/integration-1.1.5.png)
6. Open Build Settings for framework
![build settings](./resources/ios/integration-1.1.6.png)
7. Set those values accordingly:

| Name  |  Value |
|---|---|
| Build Libraries for Distribution  |  YES |
| User Script Sandboxing | NO |
| Skip Install | NO |
| Enable Module Verifier | NO |

### 1.2 Setting up framework

1. In xcode open your app `Build Phases`
2. Open `Bundle React Native code and images`
![build phases](./resources/ios/integration-1.2.2.png)
3. Copy the script
4. Change target to your framework
5. Click the + button and select `New Run Script Phase`
![new build phase](./resources/ios/integration-1.2.7.png)
6. Paste the script there and rename the step to `Bundle React Native code and images`
7. Add those files to script input files:
```
$(SRCROOT)/.xcode.env.local
$(SRCROOT)/.xcode.env
```
8. It should looks the same as the screenshot bellow:
![final build phase](./resources/ios/integration-1.2.10.png)

### 1.3 Framework files 

1. Inside your framework folder there should be .docc folder and swift file
![framework folder](./resources/ios/integration-1.3.1.png)
2. You can delete the docc folder
3. Rename swift file to `<FrameworkName>RootViewManager.swift`
4. Copy and paste the code from [this](../ios/ReactBrownfield/ReactBrownfieldRootViewManager.swift) file
5. Updated the code with your framework name (replace `<FrameworkName>`):
```swift
internal import React
internal import React_RCTAppDelegate
internal import ReactAppDependencyProvider

import UIKit

public class <FrameworkName>RootViewManager {
    public static let shared = <FrameworkName>RootViewManager()
    var reactNativeFactory: RCTReactNativeFactory?
    var reactNativeDelegate: RCTReactNativeFactoryDelegate?
  
    private init() {
      reactNativeDelegate = ReactNativeDelegate()
      reactNativeDelegate?.dependencyProvider = RCTAppDependencyProvider()
      reactNativeFactory = RCTReactNativeFactory(delegate: reactNativeDelegate!)
    }

    /// Loads a React Native view with the given module name.
    ///
    /// React components are registered as modules by using the [AppRegistry](https://reactnative.dev/docs/appregistry) API.
    /// - Parameter moduleName: Name used while registering the React Component with the `AppRegistry` API.
    /// - Parameter initialProps: Props that are going to be passed to the React Component.
    /// - Parameter launchOptions: The options app was launched with. This is usually obtained from the app delagate. This is mainly used for deep linking.
    @objc public func loadView(
        moduleName: String, initialProps: [AnyHashable: Any]?,
        launchOptions: [AnyHashable: Any]?
    ) -> UIView {
        reactNativeFactory!.rootViewFactory.view(
            withModuleName: moduleName, initialProperties: initialProps,
            launchOptions: launchOptions
        )
    }
}

class ReactNativeDelegate: RCTDefaultReactNativeFactoryDelegate {
    override func sourceURL(for bridge: RCTBridge) -> URL? {
      return self.bundleURL()
    }

    override func bundleURL() -> URL? {
        #if DEBUG
            RCTBundleURLProvider.sharedSettings().jsBundleURL(forBundleRoot: "index")
        #else
            Bundle(for: Self.self).url(forResource: "main", withExtension: "jsbundle")
        #endif
    }
}

```

6. Create new template file inside framework folder
![new target file](./resources/ios/integration-1.3.6.png)
7. Select Header file and name it `<FrameworkName>`
![new header file](./resources/ios/integration-1.3.7.png)
8. Copy and paste this code from [this](./ios/ReactBrownfield/ReactBrownfield.h) file
9. Update the code with your framework name (replace `<FrameworkName>`): 
```swift
//! Project version number for <FrameworkName>.
FOUNDATION_EXPORT double <FrameworkName>VersionNumber;

//! Project version string for <FrameworkName>.
FOUNDATION_EXPORT const unsigned char <FrameworkName>VersionString[];

// In this header, you should import all the public headers of your framework using statements like #import <<FrameworkName>/PublicHeader.h>
```
10. Framework folder should look like this:
![framework folder](./resources/ios/integration-1.3.10.png)

### 1.4 Update podfile
1. Add your new framework to `ios/Podfile`
(Same as inside this [Podfile](../ios/Podfile))
```swift
target '<project_name>' do
  ...

  // Add this:
  target '<FrameworkName>' do
    inherit! :complete
  end

  ...
end
```
2. re-install pods - `cd ios && pod install`

### 1.5 Building framework
1. Create new folder and file: `scripts/build-xcframework.sh`
2. Copy and paste [this](../scripts/build-xcframework.sh) code
3. Inside the script make sure to update your framework name:

```js
WORKSPACE=${WORKSPACE:-"<FrameworkName>"}
SCHEME=${SCHEME:-"<FrameworkName>"}
```

4. Open `package.json` and add those lines inside `scripts` field
```js
"brownfield:ios": "./scripts/build-xcframework.sh",
"brownfield:ios:release": "./scripts/build-xcframework.sh --release",
```
5. Build the framework running `brownfield:ios` or `brownfield:ios:release` script

```
# Using npm
npm run brownfield:ios:release

# OR using Yarn
yarn brownfield:ios:release
```
if you are getting `Permission denied` error run `chmod 777 scripts/build-xcframework.sh`

6. `<FrameworkName>.xcframework` should be created in ios folder

## 2. Integrating framework

### 2.1 Create new iOS app
 This part can be skipped if you already have existing app
1. Open xcode and click on `Create New Project...`
2. Pick iOS on top of the window and select App, Click `Next`
![ios app wizzard](./resources/ios/integration-2.1.2.png)
3. Choose app name, organization name and select Language: Swift, click `Next`
![ios app name](./resources/ios/integration-2.1.3.png)
4. Select folder where your project will be created and finish the setup by clicking `Next` again
5. Your empty iOS project will be created, you can test it by running the app

### 2.2 Integrating your framework files
1. Drag and drop your `<FrameworkName>.xcframework` into the iOS app root folder.
2. Select targets and click `Finish`
3. Now we need hermes engine. Go to your react native app and inside installed pods get the folder `ios/Pods/hermes-engine/destroot/Library/Frameworks/universal/hermesvm.xcframework` - if you dont see this folder make sure you have pods installed
4. As before drag and drop it to your iOS app, select targets and click `Finish`

Your iOS project folder should looks like this (`ReactBrownfield.xcframework` will be replaced with your `<FrameworkName>.xcframework`):
![ios app folder](./resources/ios/integration-2.2.5.png)

### 2.3 Using your framework

1. Open `ViewController.swift`
2. Replace `viewDidLoad` function body with this code:
```swift
 override func viewDidLoad() {
      super.viewDidLoad()
      do {
        view = ReactBrownfieldRootViewManager.shared.loadView(
          moduleName: "<YourModuleName>",
          initialProps: nil,
          launchOptions: nil
        )
      } catch {
        #warning("TODO: Handle React Native loading failures")
      }
    }
```
3. Make sure to replace `<YourModuleName>` module name with the same name you use in react-native app inside your root index.tsx:
```
AppRegistry.registerComponent("<YourModuleName>", () => App);
```

### 2.4 Running your iOS app

Now we can just run the app inside xcode. Your react native app should appear inside native iOS app

If you used debug mode to build your framework (`brownfield:ios`) app will require a Metro running to supply the js bundle. If you build the release version (`brownfield:ios:release`) it should already contains everything and metro is not needed

## 3. Troubleshooting
- If your are getting `"No such module 'React"` when building your framework, you forgot the add your target to `Podfile`. Look at step [1.4.1](#14-update-podfile) and [1.4.2](#14-update-podfile)

-  iOS app crashes with error `Library not loaded: @rpath/hermesvm.framework/hermesvm`:
You need to add hermes engine to the iOS project folder. Look at step [2.2.4](#22-integrating-your-framework-files) and [2.2.5](#22-integrating-your-framework-files)
