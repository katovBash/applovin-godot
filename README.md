# AppLovin MAX for Godot 4.7.2

A small compatibility package for Godot 4.7.2. It keeps Android and iOS calls behind `AppLovinMAXMobile.gd`, so the game can use one interstitial API on both platforms. This is an independent integration package, not an official AppLovin release.

## Contents

- `addons/applovin_max`: AppLovin's Godot GDScript API and Android AAR from [release_1_2_0](https://github.com/AppLovin/AppLovin-MAX-Godot/tree/release_1_2_0), plus the Godot 4.7 `EditorExportPlugin` V2 adapter from [Deer Rock Studios](https://github.com/DeerRockStudios/godot-applovin-max-v2). Android SDK dependency is pinned to 13.6.4.
- `ios/native-applovin`: source for a minimal Godot 4.7.2 iOS bridge. The official release's precompiled iOS bridge did not link with Godot 4.7.2. `ios/plugins` contains the device and simulator static libraries built from this source, and a `.gdip` descriptor. AppLovinSDK itself is not vendored.
- `tools/link_ios_sdk.py`: Xcode project patch for the Godot 4.7.2 export template. Godot currently does not transfer the `.gdip` Swift package dependency into its Xcode project.

## Add to a project

1. Copy `addons/applovin_max` into `res://addons/`, and enable the AppLovinMAX editor plugin. Use a Gradle Android export template. The V2 export adapter adds the AAR and the AppLovin Android SDK dependency.
2. For iOS, copy `ios/plugins/GodotAppLovinAds.gdip` and its XCFramework to `res://ios/plugins/` before export. Enable `GodotAppLovinAds` in the iOS export preset. After export, run `python3 tools/link_ios_sdk.py path/to/YourApp.xcodeproj/project.pbxproj` if your generated project matches the Godot 4.7.2 template; otherwise add the AppLovin MAX Swift package product `AppLovinSDK` version 13.6.4 to the Xcode app target manually.
3. Create `AppLovinMAXMobile.new()`, connect its `initialized`, `loaded`, `load_failed`, `closed`, and `show_failed` signals, then call `initialize(sdk_key, interstitial_unit_id, legal_url)`. Use `load_interstitial()`, `is_interstitial_ready()`, and `show_interstitial()` for an ad. Set up separate Android and iOS ad units.

The iOS bridge can be rebuilt with `GODOT_SOURCE_DIR=... APPLOVIN_SDK_XCFRAMEWORK=... ios/native-applovin/build.sh`. Supply the Godot 4.7.2 source tree with generated headers and the AppLovinSDK 13.6.4 XCFramework resolved by Swift Package Manager. Rebuild the bridge whenever Godot's native ABI changes.

No SDK key or ad unit ID is included. macOS is not supported by AppLovin MAX. The Android APK and an unsigned iOS device build were compiled with Godot 4.7.2; live ad delivery still requires your credentials and a device test.

## Licensing

The vendored AppLovin and Deer Rock Studios components are MIT licensed; see their license files in `addons/applovin_max`. The Godot compatibility code is MIT licensed; see `LICENSE`.
