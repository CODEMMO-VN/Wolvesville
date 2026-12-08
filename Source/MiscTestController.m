#import "MiscTestController.h"
#import "AdsDiagnosticLogger.h"

static const NSInteger kMinSeatIdxTo = 1;
static const NSInteger kMaxSeatIdxTo = 16;

@interface MiscTestController ()
@property (nonatomic, assign, readwrite) MiscFeatureStatus voiceWhenDeadStatus;
@property (nonatomic, assign, readwrite) MiscFeatureStatus voiceWhenMutedStatus;
@property (nonatomic, assign, readwrite) MiscFeatureStatus spamThrowStatus;
@property (nonatomic, copy, readwrite) NSString *voiceWhenDeadDetail;
@property (nonatomic, copy, readwrite) NSString *voiceWhenMutedDetail;
@property (nonatomic, copy, readwrite) NSString *spamThrowDetail;
@end

@implementation MiscTestController

- (instancetype)init {
    self = [super init];
    if (self) {
        _voiceWhenDeadEnabled = NO;
        _voiceWhenMutedEnabled = NO;
        _idxToSeatIndex = 1;
        _spamThrowEnabled = NO;

        _voiceWhenDeadStatus = MiscFeatureStatusDisabled;
        _voiceWhenMutedStatus = MiscFeatureStatusDisabled;
        _spamThrowStatus = MiscFeatureStatusDisabled;

        _voiceWhenDeadDetail = @"Disabled";
        _voiceWhenMutedDetail = @"Disabled";
        _spamThrowDetail = @"Disabled";
    }
    return self;
}

+ (NSString *)labelForStatus:(MiscFeatureStatus)status {
    switch (status) {
        case MiscFeatureStatusEnabled: return @"Enabled";
        case MiscFeatureStatusUnavailable: return @"Unavailable";
        case MiscFeatureStatusError: return @"Error";
        case MiscFeatureStatusDisabled:
        default: return @"Disabled";
    }
}

- (void)setVoiceWhenDeadEnabled:(BOOL)enabled {
    _voiceWhenDeadEnabled = enabled;
    if (!enabled) {
        self.voiceWhenDeadStatus = MiscFeatureStatusDisabled;
        self.voiceWhenDeadDetail = @"Disabled (Follows server UpdateHellChannelPatch)";
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Voice Chat Khi Chet = OFF"];
        return;
    }
    // Never bypass SFU dead-channel rules; requires authorized staging voice bridge.
    self.voiceWhenDeadStatus = MiscFeatureStatusUnavailable;
    self.voiceWhenDeadDetail = @"Unavailable (Requires authorized staging voice bridge)";
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Voice Chat Khi Chet = ON -> Unavailable (No staging voice bridge)"];
}

- (void)setVoiceWhenMutedEnabled:(BOOL)enabled {
    _voiceWhenMutedEnabled = enabled;
    if (!enabled) {
        self.voiceWhenMutedStatus = MiscFeatureStatusDisabled;
        self.voiceWhenMutedDetail = @"Disabled (Local & SFU mutes enforced)";
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Voice Chat Khi Bi Cam = OFF"];
        return;
    }
    // Never bypass BlockVoiceMuteController or server moderation mutes.
    self.voiceWhenMutedStatus = MiscFeatureStatusUnavailable;
    self.voiceWhenMutedDetail = @"Unavailable (Moderation/SFU mute cannot be bypassed)";
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Voice Chat Khi Bi Cam = ON -> Unavailable (Moderation/SFU protected)"];
}

- (void)setIdxToSeatIndex:(NSInteger)idxToSeatIndex {
    NSInteger clamped = MIN(MAX(idxToSeatIndex, kMinSeatIdxTo), kMaxSeatIdxTo);
    _idxToSeatIndex = clamped;
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:[NSString stringWithFormat:@"IdxTo (seatIdxTo) = %ld", (long)clamped]];
}

- (void)setSpamThrowEnabled:(BOOL)enabled {
    _spamThrowEnabled = enabled;
    if (!enabled) {
        self.spamThrowStatus = MiscFeatureStatusDisabled;
        self.spamThrowDetail = @"Disabled (Stopped)";
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Spam Throw Item = OFF"];
        return;
    }
    // Never send unthrottled production SendThrowItem requests or spoof ItemThrow.owned.
    self.spamThrowStatus = MiscFeatureStatusUnavailable;
    self.spamThrowDetail = [NSString stringWithFormat:@"Unavailable (No staging throw API; seatIdxTo=%ld)", (long)self.idxToSeatIndex];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:[NSString stringWithFormat:@"Spam Throw Item = ON -> Unavailable (No staging throw API, seatIdxTo=%ld)", (long)self.idxToSeatIndex]];
}

- (void)stopActiveTestsForReason:(NSString *)reason {
    if (self.spamThrowEnabled) {
        _spamThrowEnabled = NO;
        self.spamThrowStatus = MiscFeatureStatusDisabled;
        self.spamThrowDetail = [NSString stringWithFormat:@"Stopped (%@)", reason ?: @"Reset"];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:[NSString stringWithFormat:@"Stopped Spam Throw Item: %@", reason ?: @"Reset"]];
    }
}

@end
