#import "MiscSettings.h"

static NSString *const kMiscVoiceDeadKey = @"com.heallios.adscontrol.misc.voiceDead";
static NSString *const kMiscVoiceMutedKey = @"com.heallios.adscontrol.misc.voiceMuted";
static NSString *const kMiscIdxToKey = @"com.heallios.adscontrol.misc.idxTo";
static NSString *const kMiscSpamThrowKey = @"com.heallios.adscontrol.misc.spamThrow";

@implementation MiscSettings

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        if ([defaults objectForKey:kMiscVoiceDeadKey] == nil) [defaults setBool:NO forKey:kMiscVoiceDeadKey];
        if ([defaults objectForKey:kMiscVoiceMutedKey] == nil) [defaults setBool:NO forKey:kMiscVoiceMutedKey];
        if ([defaults objectForKey:kMiscIdxToKey] == nil) [defaults setInteger:1 forKey:kMiscIdxToKey];
        if ([defaults objectForKey:kMiscSpamThrowKey] == nil) [defaults setBool:NO forKey:kMiscSpamThrowKey];
        [defaults synchronize];
    }
    return self;
}

- (BOOL)voiceWhenDeadEnabled {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kMiscVoiceDeadKey];
}

- (void)setVoiceWhenDeadEnabled:(BOOL)voiceWhenDeadEnabled {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:voiceWhenDeadEnabled forKey:kMiscVoiceDeadKey];
    [defaults synchronize];
}

- (BOOL)voiceWhenMutedEnabled {
    return [[NSUserDefaults standardUserDefaults] boolForKey:kMiscVoiceMutedKey];
}

- (void)setVoiceWhenMutedEnabled:(BOOL)voiceWhenMutedEnabled {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:voiceWhenMutedEnabled forKey:kMiscVoiceMutedKey];
    [defaults synchronize];
}

- (NSInteger)idxToSeatIndex {
    NSInteger raw = [[NSUserDefaults standardUserDefaults] integerForKey:kMiscIdxToKey];
    return MIN(MAX(raw > 0 ? raw : 1, 1), 16);
}

- (void)setIdxToSeatIndex:(NSInteger)idxToSeatIndex {
    NSInteger clamped = MIN(MAX(idxToSeatIndex, 1), 16);
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:clamped forKey:kMiscIdxToKey];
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

- (void)resetDefaults {
    self.voiceWhenDeadEnabled = NO;
    self.voiceWhenMutedEnabled = NO;
    self.idxToSeatIndex = 1;
    self.spamThrowEnabled = NO;
}

@end
