<img src="https://github.com/Nutcake/ReCon/raw/main/assets/images/logo512.png" width="200"/>

# ReCon

A Resonite Contacts App

[Get it here](https://github.com/Nutcake/ReCon/releases/latest)

## Building

This is a standard Flutter application, refer to the [Flutter docs](https://docs.flutter.dev/get-started/install) on how to build it.

Currently only Android is fully supported.

The app works on other platforms, though not every feature will be functional.
For example, notifications are currently not supported on non-android builds.

### Run on an iOS simulator from Xcode

Install Flutter, Xcode, and an iOS simulator runtime. This setup was tested with Flutter 3.50.3 and Xcode 27.3. The iOS project uses Swift Package Manager for native dependencies.

From the repository root, generate the local Flutter configuration and open the workspace.

```sh
flutter build ios --simulator --debug --config-only
open ios/Runner.xcworkspace
```

Select the **Runner** scheme and an iPhone simulator, then press **⌘R**. Regenerate the Flutter configuration after changing the Flutter SDK or app dependencies.

## Screenshots
<img alt="Screenshot of ReCon's chat view" src="https://github.com/user-attachments/assets/3264ed1d-8b95-462f-a76f-0a1be64b3af4" width=198/> <img alt="Screenshot of ReCon's sessions menu" src="https://github.com/user-attachments/assets/5c3530e0-5e54-4c86-a55c-83219132f24c" width=198/> <img alt="Screenshot of ReCon's worlds menu" src="https://github.com/user-attachments/assets/69d04467-6500-4236-8b89-b81c118d7fe1" width=198/> <img alt="Screenshot of ReCon's inventory menu" src="https://github.com/user-attachments/assets/a19dbf0f-b962-453f-8004-306a4f3adb5b" width=198/>
