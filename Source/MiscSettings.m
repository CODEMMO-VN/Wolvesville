#import "MiscSettings.h"

static NSString *const kMiscThrowTargetSeatKey = @"com.heallios.adscontrol.throw.targetSeat";
static NSString *const kMiscSpamThrowKey = @"com.heallios.adscontrol.misc.spamThrow";
static NSString *const kMiscSelectedItemIdKey = @"com.heallios.adscontrol.throw.selectedItemId";
static NSString *const kMiscSpamIntervalKey = @"com.heallios.adscontrol.throw.intervalSeconds";
static NSString *const kMiscRemoveCurtainKey = @"com.heallios.adscontrol.misc.removeFirstNightCurtain";

static const NSTimeInterval kMinSpamInterval = 0.5;
static const NSTimeInterval kMaxSpamInterval = 5.0;
static const NSTimeInterval kDefaultSpamInterval = 1.5;

@implementation MiscSettings

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        if ([defaults objectForKey:kMiscThrowTargetSeatKey] == nil) [defaults setInteger:1 forKey:kMiscThrowTargetSeatKey];
        if ([defaults objectForKey:kMiscSpamThrowKey] == nil) [defaults setBool:NO forKey:kMiscSpamThrowKey];
        if ([defaults objectForKey:kMiscSelectedItemIdKey] == nil) [defaults setObject:@"" forKey:kMiscSelectedItemIdKey];
        if ([defaults objectForKey:kMiscSpamIntervalKey] == nil) [defaults setDouble:kDefaultSpamInterval forKey:kMiscSpamIntervalKey];
        if ([defaults objectForKey:kMiscRemoveCurtainKey] == nil) [defaults setBool:NO forKey:kMiscRemoveCurtainKey];
        [defaults synchronize];
    }
    return self;
}

- (NSInteger)throwTargetSeatIndex {
    NSInteger raw = [[NSUserDefaults standardUserDefaults] integerForKey:kMiscThrowTargetSeatKey];
    return MIN(MAX(raw > 0 ? raw : 1, 1), 16);
}

- (void)setThrowTargetSeatIndex:(NSInteger)throwTargetSeatIndex {
    NSInteger clamped = MIN(MAX(throwTargetSeatIndex, 1), 16);
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:clamped forKey:kMiscThrowTargetSeatKey];
    [defaults synchronize];
}

- (BOOL)spamThrowEnabled {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kMiscSpamThrowKey];
}

- (void)setSpamThrowEnabled:(BOOL)spamThrowEnabled {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:spamThrowEnabled forKey:kMiscSpamThrowKey];
    [defaults synchronize];
}

- (BOOL)removeFirstNightCurtainEnabled {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kMiscRemoveCurtainKey];
}

- (void)setRemoveFirstNightCurtainEnabled:(BOOL)removeFirstNightCurtainEnabled {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:removeFirstNightCurtainEnabled forKey:kMiscRemoveCurtainKey];
    [defaults synchronize];
}

- (NSString *)selectedThrowItemId {
    NSString *val = [[NSUserDefaults standardUserDefaults] stringForKey:kMiscSelectedItemIdKey];
    return val ?: @"";
}

- (void)setSelectedThrowItemId:(NSString *)selectedThrowItemId {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:(selectedThrowItemId ?: @"") forKey:kMiscSelectedItemIdKey];
    [defaults synchronize];
}

- (NSTimeInterval)spamIntervalSeconds {
    double raw = [[NSUserDefaults standardUserDefaults] doubleForKey:kMiscSpamIntervalKey];
    if (raw <= 0.0) return kDefaultSpamInterval;
    return MIN(MAX(raw, kMinSpamInterval), kMaxSpamInterval);
}

- (void)setSpamIntervalSeconds:(NSTimeInterval)spamIntervalSeconds {
    NSTimeInterval clamped = MIN(MAX(spamIntervalSeconds, kMinSpamInterval), kMaxSpamInterval);
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setDouble:clamped forKey:kMiscSpamIntervalKey];
    [defaults synchronize];
}

- (void)resetSpamIntervalDefault {
    self.spamIntervalSeconds = kDefaultSpamInterval;
}

- (void)resetDefaults {
    self.throwTargetSeatIndex = 1;
    self.spamThrowEnabled = NO;
    self.selectedThrowItemId = @"";
    self.spamIntervalSeconds = kDefaultSpamInterval;
    self.removeFirstNightCurtainEnabled = NO;
}

@end
