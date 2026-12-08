#import "MiscVoiceWhenDeadController.h"
#import "AdsDiagnosticLogger.h"

@interface MiscVoiceWhenDeadController ()
@property (nonatomic, assign, readwrite) BOOL enabled;
@property (nonatomic, assign, readwrite) MiscFeatureStatus status;
@property (nonatomic, copy, readwrite) NSString *detail;
@end

@implementation MiscVoiceWhenDeadController

- (instancetype)init {
    self = [super init];
    if (self) {
        _enabled = NO;
        _status = MiscFeatureStatusDisabled;
        _detail = @"Disabled (Follows server UpdateHellChannelPatch)";
    }
    return self;
}

- (void)applyEnabled:(BOOL)enabled {
    self.enabled = enabled;
    if (!enabled) {
        self.status = MiscFeatureStatusDisabled;
        self.detail = @"Disabled (Follows server UpdateHellChannelPatch)";
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Voice Chat Khi Chet = OFF"];
        return;
    }
    self.status = MiscFeatureStatusUnavailable;
    self.detail = @"Unavailable (Requires authorized staging voice bridge)";
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Voice Chat Khi Chet = ON -> Unavailable (No staging voice bridge)"];
}

- (MiscFeatureStatus)evaluateTestScenarioWithPlayerDead:(BOOL)isDead
                                            hasSfuToken:(BOOL)hasSfuToken
                                            roomChannel:(NSString *)roomChannel {
    if (!self.enabled) {
        self.status = MiscFeatureStatusDisabled;
        self.detail = @"Disabled";
        return self.status;
    }
    if (!isDead) {
        self.status = MiscFeatureStatusEnabled;
        self.detail = [NSString stringWithFormat:@"Living channel active (%@)", roomChannel ?: @"Public"];
        return self.status;
    }
    if (!hasSfuToken) {
        self.status = MiscFeatureStatusUnavailable;
        self.detail = @"Unavailable (Server SFU token required for UpdateHellChannelPatch)";
        return self.status;
    }
    self.status = MiscFeatureStatusEnabled;
    self.detail = [NSString stringWithFormat:@"Dead channel authorized (%@)", roomChannel ?: @"HellChannel"];
    return self.status;
}

@end
