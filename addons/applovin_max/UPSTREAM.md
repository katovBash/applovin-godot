# Vendored AppLovin MAX plugin

- GDScript API and Android AAR: AppLovin/AppLovin-MAX-Godot, tag `release_1_2_0` (`e59798613b31eb0947a4cf95f74427b1558c3acd`).
- Android `EditorExportPlugin` V2 adapter: DeerRockStudios/godot-applovin-max-v2, `v2fix.1` compatibility fork. Its AAR matches the upstream release.
- iOS native bridge: plugin source in `ios/native-applovin`, built against Godot 4.7.2 and AppLovinSDK 13.6.4. The upstream iOS binary is incompatible with Godot 4.7.2.
- Vendored Android code is MIT licensed; see `LICENSE` and `LICENSE-upstream`.

The plugin is kept in this repository because exported Android and iOS builds require matching native files. `Example/` resources and demo scenes are omitted from this package. Godot 4.7.2 compatibility must be rechecked whenever Godot or the native SDK changes.
