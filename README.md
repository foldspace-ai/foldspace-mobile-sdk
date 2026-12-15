# Foldspace mobile SDK

Adds the Foldspace Product Agent to native iOS and Android apps. This repository holds the compiled releases and the install instructions.

**Full documentation: [docs.foldspace.ai/mobile](https://docs.foldspace.ai/mobile/)**

> **Beta.** The current version is `0.1.0-beta.1`. It doesn't work with production agents yet. Ask your Foldspace contact for access before you add it to an app. The iOS files in this beta aren't code-signed by Foldspace yet.

## Which setup do I need?

| Your app | Install |
| :--- | :--- |
| Native iOS (Swift, SwiftUI, UIKit) | [iOS](#ios), below |
| Native Android (Kotlin, Jetpack Compose, Views) | [Android](#android), below |
| A web app inside a WebView (Capacitor, Cordova, Ionic) | Not this SDK: add the [web snippet](https://docs.foldspace.ai/start/install/) to your web app |
| React Native, Flutter | Not supported yet |

## iOS

Requires iOS 15 and Xcode 27.2 or later.

1. In Xcode, choose **File > Add Package Dependencies** and enter:

   ```
   https://github.com/foldspace-ai/foldspace-mobile-sdk
   ```

   Set the dependency rule to **Exact Version**, `0.1.0-beta.1`, and add the **Foldspace** library to your app target.

   In a `Package.swift`:

   ```swift
   dependencies: [
       .package(url: "https://github.com/foldspace-ai/foldspace-mobile-sdk", exact: "0.1.0-beta.1"),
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

Requires `minSdk` 26 and Kotlin.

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
       implementation("ai.foldspace:foldspace:0.1.0-beta.1")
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
