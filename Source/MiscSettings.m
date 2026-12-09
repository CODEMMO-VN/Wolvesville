#import "MiscSettings.h"

static NSString *const kMiscThrowTargetSeatKey = @"com.heallios.adscontrol.throw.targetSeat";
static NSString *const kMiscSpamThrowKey = @"com.heallios.adscontrol.misc.spamThrow";
static NSString *const kMiscRemoveCurtainKey = @"com.heallios.adscontrol.misc.removeFirstNightCurtain";

@implementation MiscSettings

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        if ([defaults objectForKey:kMiscThrowTargetSeatKey] == nil) [defaults setInteger:1 forKey:kMiscThrowTargetSeatKey];
        if ([defaults objectForKey:kMiscSpamThrowKey] == nil) [defaults setBool:NO forKey:kMiscSpamThrowKey];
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

- (void)resetDefaults {
    self.throwTargetSeatIndex = 1;
    self.spamThrowEnabled = NO;
    self.removeFirstNightCurtainEnabled = NO;
}

@end
