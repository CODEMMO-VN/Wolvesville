#import "MiscVoiceWhenMutedController.h"
#import "AdsDiagnosticLogger.h"

@interface MiscVoiceWhenMutedController ()
@property (nonatomic, assign, readwrite) BOOL enabled;
@property (nonatomic, assign, readwrite) MiscFeatureStatus status;
@property (nonatomic, copy, readwrite) NSString *detail;
@end

@implementation MiscVoiceWhenMutedController

- (instancetype)init {
    self = [super init];
    if (self) {
        _enabled = NO;
        _status = MiscFeatureStatusDisabled;
        _detail = @"Disabled (Local & SFU mutes enforced)";
    }
    return self;
}

- (void)applyEnabled:(BOOL)enabled {
    self.enabled = enabled;
    if (!enabled) {
        self.status = MiscFeatureStatusDisabled;
        self.detail = @"Disabled (Local & SFU mutes enforced)";
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Voice Chat Khi Bi Cam = OFF"];
        return;
    }
    self.status = MiscFeatureStatusUnavailable;
    self.detail = @"Unavailable (Moderation/SFU mute cannot be bypassed)";
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Voice Chat Khi Bi Cam = ON -> Unavailable (Moderation/SFU protected)"];
}

- (MiscFeatureStatus)evaluateMuteScenarioWithLocalMicOff:(BOOL)localMicOff
                                               peerMuted:(BOOL)peerMuted
                                         moderationMuted:(BOOL)moderationMuted
                                        connectionOnline:(BOOL)online {
    if (!self.enabled) {
        self.status = MiscFeatureStatusDisabled;
        self.detail = @"Disabled";
        return self.status;
    }
    if (!online) {
        self.status = MiscFeatureStatusError;
        self.detail = @"Error (Voice server unreachable)";
        return self.status;
    }
    if (moderationMuted) {
        self.status = MiscFeatureStatusUnavailable;
        self.detail = @"Unavailable (Moderation mute enforced by server)";
        return self.status;
    }
    if (peerMuted) {
        self.status = MiscFeatureStatusUnavailable;
        self.detail = @"Unavailable (Peer SFU mute enforced)";
        return self.status;
    }
    if (localMicOff) {
        self.status = MiscFeatureStatusDisabled;
        self.detail = @"Disabled (Local mic muted by user)";
        return self.status;
    }
    self.status = MiscFeatureStatusEnabled;
    self.detail = @"Enabled (Voice uplink permitted)";
    return self.status;
}

@end
