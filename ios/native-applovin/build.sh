#!/usr/bin/env bash
set -euo pipefail

plugin_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
godot_source="${GODOT_SOURCE_DIR:?Set GODOT_SOURCE_DIR to the Godot 4.7.2 source tree with generated headers}"
sdk_framework="${APPLOVIN_SDK_XCFRAMEWORK:?Set APPLOVIN_SDK_XCFRAMEWORK to AppLovinSDK.xcframework from Swift Package Manager}"
output="$plugin_dir/../plugins/GodotAppLovinAds.xcframework"
if [[ ! -f "$godot_source/core/version_generated.gen.h" || ! -f "$sdk_framework/Info.plist" ]]; then
  echo 'Missing generated Godot headers or AppLovinSDK.xcframework.' >&2
  exit 1
fi
build_dir="$(mktemp -d "${TMPDIR:-/tmp}/godot-applovin.XXXXXX")"
trap 'rm -rf "$build_dir"' EXIT
for target in iphoneos iphonesimulator; do
  sdk="$(xcrun --sdk "$target" --show-sdk-path)"
  if [[ "$target" == iphoneos ]]; then
    min_flag=-miphoneos-version-min=15.0
    framework_dir="$sdk_framework/ios-arm64"
    architectures=(arm64)
  else
    min_flag=-mios-simulator-version-min=15.0
    framework_dir="$sdk_framework/ios-arm64_x86_64-simulator"
    architectures=(arm64 x86_64)
  fi
  for arch in "${architectures[@]}"; do
    for source in godot_applovin_ads.mm godot_applovin_ads_module.cpp; do
      xcrun --sdk "$target" clang++ \
        -arch "$arch" -isysroot "$sdk" "$min_flag" \
        -std=gnu++17 -O2 -fobjc-arc -fblocks -fmodules -fcxx-modules \
        -fmodules-cache-path="$build_dir/modules-$target-$arch" \
        -DIOS_ENABLED -DUNIX_ENABLED -DCOREAUDIO_ENABLED -DPTRCALL_ENABLED \
        -I"$godot_source" -I"$godot_source/platform/ios" \
        -F"$framework_dir" \
        -c "$plugin_dir/$source" -o "$build_dir/$target-$arch-${source%.*}.o"
    done
    xcrun libtool -static -o "$build_dir/libGodotAppLovinAds-$target-$arch.a" "$build_dir/$target-$arch-"*.o
  done
done
xcrun lipo -create "$build_dir/libGodotAppLovinAds-iphonesimulator-arm64.a" \
  "$build_dir/libGodotAppLovinAds-iphonesimulator-x86_64.a" \
  -output "$build_dir/libGodotAppLovinAds-iphonesimulator.a"
rm -rf "$output"
xcodebuild -create-xcframework \
  -library "$build_dir/libGodotAppLovinAds-iphoneos-arm64.a" \
  -library "$build_dir/libGodotAppLovinAds-iphonesimulator.a" \
  -output "$output"
echo "$output"
