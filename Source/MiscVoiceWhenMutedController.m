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

@end
