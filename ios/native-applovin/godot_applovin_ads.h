#pragma once

#include "core/object/object.h"

#ifdef __OBJC__
@class GodotAppLovinBridge;
#else
typedef void GodotAppLovinBridge;
#endif

class GodotAppLovinAds : public Object {
	GDCLASS(GodotAppLovinAds, Object);
	static GodotAppLovinAds *singleton;
	static void _bind_methods();
	GodotAppLovinBridge *bridge;

public:
	static GodotAppLovinAds *get_singleton();
	void initialize(const String &sdk_key, const String &unit_id, const String &legal_url);
	void load_interstitial();
	bool is_interstitial_ready() const;
	void show_interstitial();
	void clear_interstitial();
	void initialized();
	void interstitial_loaded();
	void interstitial_failed_to_load();
	void interstitial_closed();
	void interstitial_failed_to_show();
	GodotAppLovinAds();
	~GodotAppLovinAds();
};
