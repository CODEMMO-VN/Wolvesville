#import "AdsFloatingPositionStore.h"
#import "AdsOverlayTheme.h"

static NSString *const kAdsNormXKey = @"com.heallios.adscontrol.normX";
static NSString *const kAdsNormYKey = @"com.heallios.adscontrol.normY";
static NSString *const kAdsLauncherVisibleKey = @"com.heallios.adscontrol.launcherVisible";
static NSString *const kAdsLauncherSizeKey = @"com.heallios.adscontrol.launcherSize";
static NSString *const kAdsMenuOpacityKey = @"com.heallios.adscontrol.menuOpacity";
static NSString *const kAdsControlEnabledKey = @"com.heallios.adscontrol.adsControlEnabled";
static NSString *const kAdsShowAllRolesKey = @"com.heallios.adscontrol.showAllPlayerRoles";
static NSString *const kMiscVoiceDeadKey = @"com.heallios.adscontrol.misc.voiceDead";
static NSString *const kMiscVoiceMutedKey = @"com.heallios.adscontrol.misc.voiceMuted";
static NSString *const kMiscIdxToKey = @"com.heallios.adscontrol.misc.idxTo";
static NSString *const kMiscSpamThrowKey = @"com.heallios.adscontrol.misc.spamThrow";

@implementation AdsFloatingPositionStore

- (CGPoint)loadNormalizedPosition {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    id storedX = [defaults objectForKey:kAdsNormXKey];
    id storedY = [defaults objectForKey:kAdsNormYKey];
    CGFloat x = storedX ? [defaults doubleForKey:kAdsNormXKey] : 0.92;
    CGFloat y = storedY ? [defaults doubleForKey:kAdsNormYKey] : 0.28;
    return CGPointMake(MIN(MAX(x, 0.0), 1.0), MIN(MAX(y, 0.0), 1.0));
}

- (void)saveNormalizedPosition:(CGPoint)normalizedPoint {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setDouble:MIN(MAX(normalizedPoint.x, 0.0), 1.0) forKey:kAdsNormXKey];
    [defaults setDouble:MIN(MAX(normalizedPoint.y, 0.0), 1.0) forKey:kAdsNormYKey];
    [defaults synchronize];
}

- (void)resetPosition {
    [self saveNormalizedPosition:CGPointMake(0.92, 0.28)];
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
        if ([defaults objectForKey:kAdsLauncherSizeKey] == nil) {
            [defaults setDouble:48.0 forKey:kAdsLauncherSizeKey];
        }
        if ([defaults objectForKey:kAdsMenuOpacityKey] == nil) {
            [defaults setDouble:0.96 forKey:kAdsMenuOpacityKey];
        }
        if ([defaults objectForKey:kAdsControlEnabledKey] == nil) {
            [defaults setBool:NO forKey:kAdsControlEnabledKey];
        }
        if ([defaults objectForKey:kAdsShowAllRolesKey] == nil) {
            [defaults setBool:NO forKey:kAdsShowAllRolesKey];
        }
        if ([defaults objectForKey:kMiscVoiceDeadKey] == nil) {
            [defaults setBool:NO forKey:kMiscVoiceDeadKey];
        }
        if ([defaults objectForKey:kMiscVoiceMutedKey] == nil) {
            [defaults setBool:NO forKey:kMiscVoiceMutedKey];
        }
        if ([defaults objectForKey:kMiscIdxToKey] == nil) {
            [defaults setInteger:1 forKey:kMiscIdxToKey];
        }
        if ([defaults objectForKey:kMiscSpamThrowKey] == nil) {
            [defaults setBool:NO forKey:kMiscSpamThrowKey];
        }
        [defaults synchronize];
    }
    return self;
}

- (BOOL)launcherVisible {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kAdsLauncherVisibleKey];
}

- (void)setLauncherVisible:(BOOL)launcherVisible {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:launcherVisible forKey:kAdsLauncherVisibleKey];
    [defaults synchronize];
}

- (CGFloat)launcherSize {
    CGFloat raw = [[NSUserDefaults standardUserDefaults] doubleForKey:kAdsLauncherSizeKey];
    return MIN(MAX(raw > 0 ? raw : 48.0, 44.0), 56.0);
}

- (void)setLauncherSize:(CGFloat)launcherSize {
    CGFloat clamped = MIN(MAX(launcherSize, 44.0), 56.0);
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setDouble:clamped forKey:kAdsLauncherSizeKey];
    [defaults synchronize];
}

- (CGFloat)menuOpacity {
    CGFloat raw = [[NSUserDefaults standardUserDefaults] doubleForKey:kAdsMenuOpacityKey];
    return MIN(MAX(raw > 0 ? raw : 0.96, 0.75), 1.0);
}

- (void)setMenuOpacity:(CGFloat)menuOpacity {
    CGFloat clamped = MIN(MAX(menuOpacity, 0.75), 1.0);
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setDouble:clamped forKey:kAdsMenuOpacityKey];
    [defaults synchronize];
}

- (BOOL)isDarkTheme {
    return [AdsOverlayTheme isDarkMode];
}

- (void)setIsDarkTheme:(BOOL)isDarkTheme {
    [AdsOverlayTheme setCurrentThemeMode:(isDarkTheme ? AdsThemeModeDark : AdsThemeModeLight)];
}

- (BOOL)adsControlEnabled {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kAdsControlEnabledKey];
}

- (void)setAdsControlEnabled:(BOOL)adsControlEnabled {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:adsControlEnabled forKey:kAdsControlEnabledKey];
    [defaults synchronize];
}

- (BOOL)showAllPlayerRoles {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kAdsShowAllRolesKey];
}

- (void)setShowAllPlayerRoles:(BOOL)showAllPlayerRoles {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:showAllPlayerRoles forKey:kAdsShowAllRolesKey];
    [defaults synchronize];
}

- (BOOL)miscVoiceWhenDead {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kMiscVoiceDeadKey];
}

- (void)setMiscVoiceWhenDead:(BOOL)miscVoiceWhenDead {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:miscVoiceWhenDead forKey:kMiscVoiceDeadKey];
    [defaults synchronize];
}

- (BOOL)miscVoiceWhenMuted {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kMiscVoiceMutedKey];
}

- (void)setMiscVoiceWhenMuted:(BOOL)miscVoiceWhenMuted {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:miscVoiceWhenMuted forKey:kMiscVoiceMutedKey];
    [defaults synchronize];
}

- (NSInteger)miscIdxTo {
    NSInteger raw = [[NSUserDefaults standardUserDefaults] integerForKey:kMiscIdxToKey];
    return MIN(MAX(raw > 0 ? raw : 1, 1), 16);
}

- (void)setMiscIdxTo:(NSInteger)miscIdxTo {
    NSInteger clamped = MIN(MAX(miscIdxTo, 1), 16);
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:clamped forKey:kMiscIdxToKey];
    [defaults synchronize];
}

- (BOOL)miscSpamThrow {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kMiscSpamThrowKey];
}

- (void)setMiscSpamThrow:(BOOL)miscSpamThrow {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:miscSpamThrow forKey:kMiscSpamThrowKey];
    [defaults synchronize];
}

- (void)resetDefaults {
    self.launcherVisible = YES;
    self.launcherSize = 48.0;
    self.menuOpacity = 0.96;
    self.isDarkTheme = YES;
}

@end
