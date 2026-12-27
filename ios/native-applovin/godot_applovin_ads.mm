#include "godot_applovin_ads.h"
#include "core/object/class_db.h"

#import <AppLovinSDK/AppLovinSDK.h>

GodotAppLovinAds *GodotAppLovinAds::singleton = nullptr;

@interface GodotAppLovinBridge : NSObject <MAAdDelegate>
@property(nonatomic, strong) MAInterstitialAd *ad;
@property(nonatomic, assign) BOOL loading;
@property(nonatomic, assign) BOOL started;
@property(nonatomic, assign) NSUInteger generation;
- (void)initialize:(NSString *)sdkKey unitID:(NSString *)unitID legalURL:(NSString *)legalURL;
- (void)load;
- (void)show;
- (void)clear;
@end

@implementation GodotAppLovinBridge

- (void)initialize:(NSString *)sdkKey unitID:(NSString *)unitID legalURL:(NSString *)legalURL {
	if (sdkKey.length == 0 || unitID.length == 0 || self.started) return;
	self.started = YES;
	const NSUInteger generation = self.generation;
	ALSdk *sdk = [ALSdk shared];
	if ([legalURL hasPrefix:@"https://"]) {
		NSURL *url = [NSURL URLWithString:legalURL];
		sdk.settings.termsAndPrivacyPolicyFlowSettings.privacyPolicyURL = url;
		sdk.settings.termsAndPrivacyPolicyFlowSettings.termsOfServiceURL = url;
		sdk.settings.termsAndPrivacyPolicyFlowSettings.enabled = YES;
	}
	ALSdkInitializationConfiguration *config = [ALSdkInitializationConfiguration configurationWithSdkKey:sdkKey];
	__weak GodotAppLovinBridge *weakSelf = self;
	[sdk initializeWithConfiguration:config completionHandler:^(ALSdkConfiguration *configuration) {
		GodotAppLovinBridge *strongSelf = weakSelf;
		if (strongSelf == nil || strongSelf.generation != generation) return;
		strongSelf.ad = [[MAInterstitialAd alloc] initWithAdUnitIdentifier:unitID];
		strongSelf.ad.delegate = strongSelf;
		GodotAppLovinAds *plugin = GodotAppLovinAds::get_singleton();
		if (plugin != nullptr) plugin->initialized();
	}];
}

- (void)load {
	if (self.ad == nil || self.loading || self.ad.isReady) return;
	self.loading = YES;
	[self.ad loadAd];
}

- (void)show {
	if (self.ad.isReady) [self.ad showAd];
}

- (void)clear {
	self.generation += 1;
	self.ad.delegate = nil;
	self.ad = nil;
	self.loading = NO;
}

- (void)didLoadAd:(MAAd *)ad {
	self.loading = NO;
	GodotAppLovinAds *plugin = GodotAppLovinAds::get_singleton();
	if (plugin != nullptr) plugin->interstitial_loaded();
}

- (void)didFailToLoadAdForAdUnitIdentifier:(NSString *)adUnitIdentifier withError:(MAError *)error {
	self.loading = NO;
	NSLog(@"Godot MAX interstitial load failed: %@", error.message);
	GodotAppLovinAds *plugin = GodotAppLovinAds::get_singleton();
	if (plugin != nullptr) plugin->interstitial_failed_to_load();
}

- (void)didDisplayAd:(MAAd *)ad {}
- (void)didClickAd:(MAAd *)ad {}

- (void)didHideAd:(MAAd *)ad {
	GodotAppLovinAds *plugin = GodotAppLovinAds::get_singleton();
	if (plugin != nullptr) plugin->interstitial_closed();
}

- (void)didFailToDisplayAd:(MAAd *)ad withError:(MAError *)error {
	NSLog(@"Godot MAX interstitial display failed: %@", error.message);
	GodotAppLovinAds *plugin = GodotAppLovinAds::get_singleton();
	if (plugin != nullptr) plugin->interstitial_failed_to_show();
}
@end

void GodotAppLovinAds::_bind_methods() {
	ClassDB::bind_method(D_METHOD("initialize", "sdk_key", "unit_id", "legal_url"), &GodotAppLovinAds::initialize);
	ClassDB::bind_method(D_METHOD("load_interstitial"), &GodotAppLovinAds::load_interstitial);
	ClassDB::bind_method(D_METHOD("is_interstitial_ready"), &GodotAppLovinAds::is_interstitial_ready);
	ClassDB::bind_method(D_METHOD("show_interstitial"), &GodotAppLovinAds::show_interstitial);
	ClassDB::bind_method(D_METHOD("clear_interstitial"), &GodotAppLovinAds::clear_interstitial);
	ADD_SIGNAL(MethodInfo("initialized"));
	ADD_SIGNAL(MethodInfo("interstitial_loaded"));
	ADD_SIGNAL(MethodInfo("interstitial_failed_to_load"));
	ADD_SIGNAL(MethodInfo("interstitial_closed"));
	ADD_SIGNAL(MethodInfo("interstitial_failed_to_show"));
}

GodotAppLovinAds *GodotAppLovinAds::get_singleton() { return singleton; }
GodotAppLovinAds::GodotAppLovinAds() { singleton = this; bridge = [[GodotAppLovinBridge alloc] init]; }
GodotAppLovinAds::~GodotAppLovinAds() { [bridge clear]; bridge = nil; singleton = nullptr; }
void GodotAppLovinAds::initialize(const String &sdk_key, const String &unit_id, const String &legal_url) {
	[bridge initialize:[NSString stringWithUTF8String:sdk_key.utf8().get_data()]
	            unitID:[NSString stringWithUTF8String:unit_id.utf8().get_data()]
	          legalURL:[NSString stringWithUTF8String:legal_url.utf8().get_data()]];
}
void GodotAppLovinAds::load_interstitial() { [bridge load]; }
bool GodotAppLovinAds::is_interstitial_ready() const { return bridge.ad.isReady; }
void GodotAppLovinAds::show_interstitial() { [bridge show]; }
void GodotAppLovinAds::clear_interstitial() { [bridge clear]; }
void GodotAppLovinAds::initialized() { emit_signal("initialized"); }
void GodotAppLovinAds::interstitial_loaded() { emit_signal("interstitial_loaded"); }
void GodotAppLovinAds::interstitial_failed_to_load() { emit_signal("interstitial_failed_to_load"); }
void GodotAppLovinAds::interstitial_closed() { emit_signal("interstitial_closed"); }
void GodotAppLovinAds::interstitial_failed_to_show() { emit_signal("interstitial_failed_to_show"); }
