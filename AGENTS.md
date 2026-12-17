# Foldspace mobile SDK: guide for coding agents

You are adding the Foldspace Product Agent to an iOS or Android app. This file is enough to do the install. Follow the steps in order and don't skip the checks.

- Full docs: https://docs.foldspace.ai/mobile/. Every page also exists as Markdown: add `.md` to its path, for example https://docs.foldspace.ai/mobile/install-ios.md.
- This repository holds compiled releases. There is no source to read or build here.

## Before you start: ask the developer

Never invent these. If one is missing, ask, or leave the placeholder and say so in your answer.

| You need | Where it comes from |
| :--- | :--- |
| Product key | Agent Studio → Setup: the `EU-…` value in the install snippet |
| Agent name | Agent Studio → Setup: the **Agent Key** |
| Environment | Production, unless the developer says the agent lives on Foldspace's development environment |
| The user's stable id | The app's own signed-in user. Not the email. |
| The app's API token | The function the app already uses to authenticate its own API calls |

## Which setup

| The app | Do this |
| :--- | :--- |
| Native iOS (Swift, SwiftUI, UIKit) | [iOS](#ios) |
| Native Android (Kotlin, Compose, Views) | [Android](#android) |
| A web app in a WebView (Capacitor, Cordova, Ionic) | Not this SDK. Use the web snippet: https://docs.foldspace.ai/customize/webview-apps.md |
| React Native, Flutter | Not supported. Stop and tell the developer. |

## iOS

### 1. Check the app

| Check | Needed |
| :--- | :--- |
| Deployment target | iOS 15 or later |
| Xcode | 27.2 or later |
| Package manager | Swift Package Manager. There is no CocoaPod. |
| `grep -rn "AppShortcutsProvider" --include="*.swift" .` | Remember the result: it decides the library in step 2 and the code in step 6 |

### 2. Add the package

Package URL `https://github.com/foldspace-ai/foldspace-mobile-sdk`, from version `0.1.3`. Pick one library. Both use `import Foldspace` and have the same API:

| The app | Library |
| :--- | :--- |
| Has no `AppShortcutsProvider` | `Foldspace` |
| Already has an `AppShortcutsProvider` | `FoldspaceCore`. With `Foldspace`, the app's own shortcuts stop working in Siri on iOS 27.3 and later. |

Add it to the **app target only**: not to widgets, extensions or tests. If several app targets compile the same entry point, add it to each of them, with the `Info.plist` key and the Siri file from step 6.

- **XcodeGen, Tuist or `Package.swift`:** add the package and the product there, then regenerate.
- **A plain `.xcodeproj`:** in Xcode, **File → Add Package Dependencies**. Without Xcode's UI, edit `project.pbxproj`. It needs five entries, each with a new unique 24-character hex id (replace `FoldspaceCore` with `Foldspace` if that's your library):

  ```
  /* XCRemoteSwiftPackageReference section */
  <PKG> = { isa = XCRemoteSwiftPackageReference; repositoryURL = "https://github.com/foldspace-ai/foldspace-mobile-sdk"; requirement = { kind = upToNextMajorVersion; minimumVersion = 0.1.3; }; };
  /* XCSwiftPackageProductDependency section */
  <PROD> = { isa = XCSwiftPackageProductDependency; package = <PKG>; productName = FoldspaceCore; };
  /* PBXBuildFile section */
  <FILE> = { isa = PBXBuildFile; productRef = <PROD>; };
  ```

  A project with no packages yet has none of these sections: create them. Two app targets need their own `<PROD>` and `<FILE>` each, and share `<PKG>`.

  Then add `<PKG>` to `packageReferences` of the `PBXProject` (create the list if it's missing), `<PROD>` to `packageProductDependencies` of the app target, and `<FILE>` to `files` of the app target's `PBXFrameworksBuildPhase`. Check with `plutil -lint`. New Swift files also need a `PBXFileReference`, a place in a `PBXGroup`, a `PBXBuildFile` and an entry in the target's `PBXSourcesBuildPhase`, unless the project uses synchronized folders.
- **The target also builds for macOS:** the SDK is iOS only. Add `platformFilter = ios;` to `<FILE>` and wrap all the Foldspace code in `#if os(iOS)`: the import, the calls, the whole Siri file and the `AppShortcut` line.

### 3. Start at launch

Once, on the main thread, in the app's entry point:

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

- UIKit: the same call in `application(_:didFinishLaunchingWithOptions:)`.
- An agent on Foldspace's development environment: add `environment: .development`. A Debug build with a production agent doesn't need it.

### 4. Identify the user

Call `identify` where the app signs the user in, and at launch when a user is already signed in. Call `reset` where the app signs out.

```swift
Foldspace.identify(user: .init(id: account.id, email: account.email, name: account.displayName))
Foldspace.reset()   // at sign-out
```

Only `id` is required. If the app has no sign-in, leave this step out and say so.

Call `reset` only when a signed-in user signs out, never at launch: it clears the agent and loads it again. If the app has one listener for its sign-in state, it also runs at launch with no user. Do nothing in that case: remember whether a user was signed in, and call `reset` only then.

### 5. Share the API token

Right after `start`. Return the token the app already sends to its own API, or `nil` when signed out:

```swift
Foldspace.registerHostFunction("getAuthToken") { _ in
    try await session.currentAccessToken()
}
```

If the app has no API token, leave this step out and say so. Don't register a function that always returns `nil`.

### 6. Voice and Siri

Voice: add this key to the app target's `Info.plist`. Without it the voice buttons are hidden.

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Talk to the assistant with your voice.</string>
```

Siri: add this file to the app target. Keep `@available(iOS 16.0, *)` as it is, whatever the deployment target.

```swift
import AppIntents
import Foldspace

@available(iOS 16.0, *)
struct AskAgentIntent: AppIntent {
    static let title: LocalizedStringResource = "Ask the agent"
    static let description = IntentDescription("Ask the app's AI agent a question, or tell it what to do in the app.")
    static let openAppWhenRun = true

    @Parameter(title: "Request", requestValueDialog: "What do you want to ask?")
    var request: String

    @MainActor
    func perform() async throws -> some IntentResult {
        Foldspace.ask(request, source: "siri") // keep "siri": `systemAssistant: false` uses it to turn Siri off
        return .result()
    }
}
```

Then the shortcut. An app can have only **one** `AppShortcutsProvider`:

- **The app already has one:** add this line to its `appShortcuts`. Don't create a second provider, and don't wrap the line in `if #available`: neither compiles.

  ```swift
  AppShortcut(intent: AskAgentIntent(), phrases: ["Ask \(.applicationName)"],
              shortTitle: "Ask the agent", systemImageName: "sparkles")
  ```

- **It has none:** add this to the same file:

  ```swift
  @available(iOS 16.0, *)
  struct AppShortcuts: AppShortcutsProvider {
      static var appShortcuts: [AppShortcut] {
          AppShortcut(intent: AskAgentIntent(), phrases: ["Ask \(.applicationName)"],
                      shortTitle: "Ask the agent", systemImageName: "sparkles")
      }
  }
  ```

Never list the Foldspace package in an `AppIntentsPackage`: it stops every App Intent in the app from registering.

### 7. Check

```bash
xcodebuild -scheme "<app scheme>" -destination 'generic/platform=iOS Simulator' build
```

Then run the app. The launcher, a small button on the edge of the screen, shows over the first screen a few seconds after launch. Tap it and send a message. Siri phrases need a real device.

## Android

### 1. Check the app

| Check | Needed | If it's lower |
| :--- | :--- | :--- |
| `minSdk` | 26 | Raise it. Ask first: it drops Android 7 and older devices. |
| `compileSdk` | 36 | Raise it. It doesn't change which devices can install the app. |
| Android Gradle Plugin | 8.9.1, which needs Gradle 8.11.1 | Update the plugin and the Gradle wrapper |
| Kotlin | 2.1 | Update it, with KSP and the Compose compiler plugin to the matching version |
| JDK that runs Gradle | 17 | |

The versions are in `gradle/libs.versions.toml`, `app/build.gradle(.kts)` and `gradle/wrapper/gradle-wrapper.properties`.

### 2. Add the repository and the dependency

In `settings.gradle.kts`, next to `google()` and `mavenCentral()` inside `dependencyResolutionManagement { repositories { … } }`. Not inside `pluginManagement`, and not in `app/build.gradle.kts`:

```kotlin
maven("https://foldspace-ai.github.io/foldspace-mobile-sdk/maven")
```

In a Groovy `settings.gradle`: `maven { url 'https://foldspace-ai.github.io/foldspace-mobile-sdk/maven' }`.

In the app module's `build.gradle.kts`, or through the version catalog if the app uses one:

```kotlin
dependencies {
    implementation("ai.foldspace:foldspace:0.1.3")
}
```

### 3. Start in `Application.onCreate`

Once, on the main thread. If the app has no `Application` class, create one and register it in `AndroidManifest.xml` with `android:name=".MyApp"` on `<application>`. Don't call `start` from an `Activity`.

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

An agent on Foldspace's development environment: add `environment = Foldspace.Environment.DEVELOPMENT`. A debug build with a production agent doesn't need it.

### 4. Identify the user

Call `identify` where the app signs the user in, and at launch when a user is already signed in. Call `reset` where the app signs out.

```kotlin
Foldspace.identify(Foldspace.User(id = account.id, email = account.email, name = account.displayName))
Foldspace.reset()   // at sign-out
```

Only `id` is required. If the app has no sign-in, leave this step out and say so.

Call `reset` only when a signed-in user signs out, never at launch: it clears the agent and loads it again. If the app has one listener for its sign-in state, it also runs at launch with no user. Do nothing in that case: remember whether a user was signed in, and call `reset` only then.

### 5. Share the API token

Right after `start`. Return the token the app already sends to its own API, or `null` when signed out:

```kotlin
Foldspace.registerHostFunction("getAuthToken") { session.accessToken() }
```

If the app has no API token, leave this step out and say so. Don't register a function that always returns `null`.

### 6. Voice and the launcher shortcut

Nothing to add. The SDK's manifest brings the microphone permission, asks for it when the user first taps the microphone, and adds an "Ask *your app*" shortcut to the app icon.

### 7. Check

```bash
./gradlew :app:assembleDebug
```

Then run the app. The launcher, a small button on the edge of the screen, shows over the first screen a few seconds after launch. Tap it and send a message.

## If something fails

| You see | Do this |
| :--- | :--- |
| iOS: `'AskAgentIntent' is only available in iOS 17.0 or newer` or `ambiguous use of 'buildOptional'` | Use `@available(iOS 16.0, *)` on `AskAgentIntent` and no `if #available` in the provider |
| iOS: `Only 1 'AppIntents.AppShortcutsProvider' conformance is allowed` | Remove the new provider and add the `AppShortcut` line to the app's own |
| iOS: no voice buttons | `NSMicrophoneUsageDescription` is missing from the app target's `Info.plist` |
| Android: the `checkDebugAarMetadata` task fails | `compileSdk` is below 36 or the Android Gradle Plugin is older than 8.9.1 |
| Android: the manifest merger fails on `minSdkVersion` | `minSdk` is below 26 |
| Android: `Could not find ai.foldspace:foldspace` | The Foldspace repository is missing from `dependencyResolutionManagement` |
| The app builds but the launcher doesn't show | Read the log: iOS subsystem `ai.foldspace.sdk`, Android Logcat tags starting with `Foldspace`. Check the product key, the agent name and the environment. |
| Anything else | https://docs.foldspace.ai/mobile/troubleshooting.md |

## Rules

- Call `start` once, from the app target only.
- Use the public API only: https://docs.foldspace.ai/mobile/reference.md. Don't guess method names.
- Never hard-code a user's token, and never log what `getAuthToken` returns.
- Register small, specific host functions. Never one that opens any URL, reads any file or runs any query.
- Never call `Foldspace.setConsent(true)` unless the user agreed on one of the app's own screens.

## What to tell the developer when you finish

1. What you added and where, and whether the app builds.
2. Which user id you used, and which function returns the token. Ask them to confirm both.
3. What you left out, and why: no sign-in, no API token, a placeholder key.
4. What only they can check: the agent answers in the running app, and the Siri phrase on a real iPhone.

## Next steps

- Open a screen of the app from an action: https://docs.foldspace.ai/mobile/navigation.md
- Build actions that use the app's API: https://docs.foldspace.ai/mobile/actions.md. They are hosted by Foldspace, so a change needs no app release.
- The website and the app share the agent and its actions. Set `runsOn` on an action that works in some places only: a list of `"desktop"`, `"mobileWeb"`, `"ios"` and `"android"`. Without it, the action is offered everywhere. An action that reads the web page needs `["desktop", "mobileWeb"]`; one that needs the app needs `["ios", "android"]`. In the app, `ctx.frame.platform` is `"ios"` or `"android"`.
- Navigation routes work on the website only. In the app, use an action that opens a screen.
- Configuration and user consent: https://docs.foldspace.ai/mobile/configuration.md and https://docs.foldspace.ai/mobile/security.md
