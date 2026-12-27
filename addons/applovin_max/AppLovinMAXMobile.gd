extends RefCounted
class_name AppLovinMAXMobile

## Shared interstitial API for Godot 4.7 Android and iOS exports.
signal initialized
signal loaded
signal load_failed
signal closed
signal show_failed

var _unit_id := ""
var _ios_ads: Object
var _initialization_listener: AppLovinMAX.InitializationListener
var _interstitial_listener: AppLovinMAX.InterstitialAdEventListener


func initialize(sdk_key: String, unit_id: String, legal_url: String = "") -> bool:
	if sdk_key.is_empty() or unit_id.is_empty():
		return false
	_unit_id = unit_id
	if OS.has_feature("ios"):
		if not Engine.has_singleton("GodotAppLovinAds"):
			return false
		_ios_ads = Engine.get_singleton("GodotAppLovinAds")
		_ios_ads.connect("initialized", func() -> void: initialized.emit())
		_ios_ads.connect("interstitial_loaded", func() -> void: loaded.emit())
		_ios_ads.connect("interstitial_failed_to_load", func() -> void: load_failed.emit())
		_ios_ads.connect("interstitial_closed", func() -> void: closed.emit())
		_ios_ads.connect("interstitial_failed_to_show", func() -> void: show_failed.emit())
		_ios_ads.call("initialize", sdk_key, unit_id, legal_url)
		return true
	if not OS.has_feature("android") or not Engine.has_singleton("AppLovinMAXGodotPlugin"):
		return false
	if legal_url.begins_with("https://"):
		AppLovinMAX.set_privacy_policy_url(legal_url)
		AppLovinMAX.set_terms_of_service_url(legal_url)
		AppLovinMAX.set_terms_and_privacy_policy_flow_enabled(true)
	_interstitial_listener = AppLovinMAX.InterstitialAdEventListener.new()
	_interstitial_listener.on_ad_loaded = _on_android_loaded
	_interstitial_listener.on_ad_load_failed = _on_android_load_failed
	_interstitial_listener.on_ad_hidden = _on_android_closed
	_interstitial_listener.on_ad_display_failed = _on_android_show_failed
	AppLovinMAX.set_interstitial_ad_listener(_interstitial_listener)
	_initialization_listener = AppLovinMAX.InitializationListener.new()
	_initialization_listener.on_sdk_initialized = func(_configuration) -> void: initialized.emit()
	AppLovinMAX.initialize(sdk_key, _initialization_listener, [unit_id])
	return true


func is_interstitial_ready() -> bool:
	if _ios_ads != null:
		return _ios_ads.call("is_interstitial_ready")
	return Engine.has_singleton("AppLovinMAXGodotPlugin") and AppLovinMAX.is_interstitial_ready(_unit_id)


func load_interstitial() -> void:
	if _ios_ads != null:
		_ios_ads.call("load_interstitial")
	elif Engine.has_singleton("AppLovinMAXGodotPlugin"):
		AppLovinMAX.load_interstitial(_unit_id)


func show_interstitial() -> void:
	if _ios_ads != null:
		_ios_ads.call("show_interstitial")
	elif Engine.has_singleton("AppLovinMAXGodotPlugin"):
		AppLovinMAX.show_interstitial(_unit_id)


func _on_android_loaded(ad_unit_id: String, _ad_info) -> void:
	if ad_unit_id == _unit_id:
		loaded.emit()


func _on_android_load_failed(ad_unit_id: String, _error) -> void:
	if ad_unit_id == _unit_id:
		load_failed.emit()


func _on_android_closed(ad_unit_id: String, _ad_info) -> void:
	if ad_unit_id == _unit_id:
		closed.emit()


func _on_android_show_failed(ad_unit_id: String, _error, _ad_info) -> void:
	if ad_unit_id == _unit_id:
		show_failed.emit()
