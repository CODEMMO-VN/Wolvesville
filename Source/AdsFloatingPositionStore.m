#import "AdsFloatingPositionStore.h"

static NSString *const kAdsNormXKey = @"com.heallios.adscontrol.normX";
static NSString *const kAdsNormYKey = @"com.heallios.adscontrol.normY";
static NSString *const kAdsLauncherVisibleKey = @"com.heallios.adscontrol.launcherVisible";

@implementation AdsFloatingPositionStore

- (CGPoint)loadNormalizedPosition {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    id storedX = [defaults objectForKey:kAdsNormXKey];
    id storedY = [defaults objectForKey:kAdsNormYKey];
    CGFloat x = storedX ? [defaults doubleForKey:kAdsNormXKey] : 0.92;
    CGFloat y = storedY ? [defaults doubleForKey:kAdsNormYKey] : 0.28;
    x = MIN(MAX(x, 0.0), 1.0);
    y = MIN(MAX(y, 0.0), 1.0);
    return CGPointMake(x, y);
}

- (void)saveNormalizedPosition:(CGPoint)normalizedPoint {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setDouble:MIN(MAX(normalizedPoint.x, 0.0), 1.0) forKey:kAdsNormXKey];
    [defaults setDouble:MIN(MAX(normalizedPoint.y, 0.0), 1.0) forKey:kAdsNormYKey];
    [defaults synchronize];
}

@end

@implementation AdsControlSettings

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        if ([defaults objectForKey:kAdsLauncherVisibleKey] == nil) {
            [defaults setBool:YES forKey:kAdsLauncherVisibleKey];
        }
    }
    return self;
}

- (BOOL)launcherVisible {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kAdsLauncherVisibleKey];
}

- (void)setLauncherVisible:(BOOL)launcherVisible {
    [[NSUserDefaults standardUserDefaults] setBool:launcherVisible forKey:kAdsLauncherVisibleKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

@end
