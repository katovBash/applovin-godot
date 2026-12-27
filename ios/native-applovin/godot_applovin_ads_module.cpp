#include "godot_applovin_ads.h"
#include "core/config/engine.h"

static GodotAppLovinAds *ads = nullptr;

void godot_applovin_ads_init() {
	ads = memnew(GodotAppLovinAds);
	Engine::get_singleton()->add_singleton(Engine::Singleton("GodotAppLovinAds", ads));
}

void godot_applovin_ads_deinit() {
	if (ads != nullptr) {
		memdelete(ads);
		ads = nullptr;
	}
}
