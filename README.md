# Foldspace mobile SDK

Adds the Foldspace Product Agent to native iOS and Android apps. This repository holds the compiled releases and the install instructions.

**Full documentation: [docs.foldspace.ai/mobile](https://docs.foldspace.ai/mobile/)**

**Using a coding agent (Claude Code, Cursor, Codex)?** Give it [AGENTS.md](AGENTS.md): every step, the checks, and the fix for each build error.

## Which setup do I need?

| Your app | Install |
| :--- | :--- |
| Native iOS (Swift, SwiftUI, UIKit) | [iOS](#ios), below |
| Native Android (Kotlin, Jetpack Compose, Views) | [Android](#android), below |
| A web app inside a WebView (Capacitor, Cordova, Ionic) | The web snippet in your web app: see [WebView apps](https://docs.foldspace.ai/customize/webview-apps/) |
| React Native, Flutter | Not supported |

## iOS

Requires iOS 15 and Xcode 27.2 or later.

1. In Xcode, choose **File > Add Package Dependencies** and enter:

   ```
   https://github.com/foldspace-ai/foldspace-mobile-sdk
   ```

   Set the dependency rule to **Up to Next Major Version** from `0.1.4`, and add the **Foldspace** library to your app target. If your app has its own Siri shortcuts (an `AppShortcutsProvider`), add **FoldspaceCore** instead. The code is the same.

   In a `Package.swift`:

   ```swift
   dependencies: [
       .package(url: "https://github.com/foldspace-ai/foldspace-mobile-sdk", from: "0.1.4"),
   ],
   targets: [
       .target(name: "MyApp", dependencies: [
           .product(name: "Foldspace", package: "foldspace-mobile-sdk"),
       ]),
   ]
   ```

2. Start the agent at launch:

   ```swift
   import Foldspace
   import SwiftUI

   @main
   struct MyApp: App {
       init() {
           Foldspace.start(productKey: "YOUR-PRODUCT-KEY", agentName: "YOUR-AGENT-NAME")
       }

       var body: some Scene {
           WindowGroup { ContentView() }
       }
   }
   ```

3. Tell the agent who the user is after sign-in, and reset it at sign-out:

   ```swift
   Foldspace.identify(user: .init(id: account.id, email: account.email, name: account.displayName))
   Foldspace.reset()   // at sign-out
   ```

4. For voice, add `NSMicrophoneUsageDescription` to your app's `Info.plist`.

Next: [Install on iOS](https://docs.foldspace.ai/mobile/install-ios/) covers Siri, your API token and identity verification.

## Android

Requires `minSdk` 26, `compileSdk` 36, Android Gradle Plugin 8.9.1 and Kotlin 2.1, or later.

1. Add the Foldspace repository in `settings.gradle.kts`:

   ```kotlin
   dependencyResolutionManagement {
       repositories {
           google()
           mavenCentral()
           maven("https://foldspace-ai.github.io/foldspace-mobile-sdk/maven")
       }
   }
   ```

2. Add the dependency in `app/build.gradle.kts`:

   ```kotlin
   dependencies {
       implementation("ai.foldspace:foldspace:0.1.4")
   }
   ```

3. Start the agent in your `Application` class:

   ```kotlin
   import ai.foldspace.sdk.Foldspace
   import android.app.Application

   class MyApp : Application() {
       override fun onCreate() {
           super.onCreate()
           Foldspace.start(this, productKey = "YOUR-PRODUCT-KEY", agentName = "YOUR-AGENT-NAME")
       }
   }
   ```

4. Tell the agent who the user is after sign-in, and reset it at sign-out:

   ```kotlin
   Foldspace.identify(Foldspace.User(id = account.id, email = account.email, name = account.displayName))
   Foldspace.reset()   // at sign-out
   ```

The SDK adds the microphone permission for voice. To leave it out, see [Install on Android](https://docs.foldspace.ai/mobile/install-android/), which also covers your API token and identity verification.

## Documentation

- [Overview](https://docs.foldspace.ai/mobile/)
- [Configuration](https://docs.foldspace.ai/mobile/configuration/)
- [Actions in mobile apps](https://docs.foldspace.ai/mobile/actions/)
- [Security and privacy](https://docs.foldspace.ai/mobile/security/)
- [SDK reference](https://docs.foldspace.ai/mobile/reference/)
- [Troubleshooting](https://docs.foldspace.ai/mobile/troubleshooting/)
