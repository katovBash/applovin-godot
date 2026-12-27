@tool
extends EditorPlugin

# V2 wrapper for the AppLovin MAX AAR (which ships as a v1 plugin from AppLovin
# and does not work in Godot 4.6.2 via the deprecated .gdap mechanism).
# This wrapper reuses the same .aar but exposes it to the Android export
# pipeline through the modern EditorExportPlugin V2 API.

var _export_plugin: AndroidExportPlugin


func _enter_tree() -> void:
	_export_plugin = AndroidExportPlugin.new()
	add_export_plugin(_export_plugin)


func _exit_tree() -> void:
	remove_export_plugin(_export_plugin)
	_export_plugin = null


class AndroidExportPlugin extends EditorExportPlugin:

	const PLUGIN_NAME := "AppLovinMAXGodotPlugin"
	const AAR_PATH    := "res://addons/applovin_max/bin/AppLovinMAXGodotPlugin.aar"

	func _get_name() -> String:
		return PLUGIN_NAME

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		return PackedStringArray([AAR_PATH])

	func _get_android_dependencies(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		# The AppLovin SDK itself — the AAR only contains the Godot↔Android
		# bridge, not the SDK.
		return PackedStringArray(["com.applovin:applovin-sdk:13.6.4"])

	func _get_android_dependencies_maven_repos(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		return PackedStringArray(["https://repo.maven.apache.org/maven2"])
