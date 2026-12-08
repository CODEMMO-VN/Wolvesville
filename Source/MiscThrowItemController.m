#import "MiscThrowItemController.h"
#import "AdsDiagnosticLogger.h"

@interface MiscThrowItemController ()
@property (nonatomic, assign, readwrite) BOOL enabled;
@property (nonatomic, assign, readwrite) MiscFeatureStatus status;
@property (nonatomic, copy, readwrite) NSString *detail;
@end

@implementation MiscThrowItemController

- (instancetype)init {
    self = [super init];
    if (self) {
        _enabled = NO;
        _status = MiscFeatureStatusDisabled;
        _detail = @"Disabled";
    }
    return self;
}

- (void)applyEnabled:(BOOL)enabled targetSeatIdx:(NSInteger)seatIdxTo {
    self.enabled = enabled;
    if (!enabled) {
        self.status = MiscFeatureStatusDisabled;
        self.detail = @"Disabled (Stopped)";
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:@"Spam Throw Item = OFF"];
        return;
    }
    self.status = MiscFeatureStatusUnavailable;
    self.detail = [NSString stringWithFormat:@"Unavailable (No staging throw API; seatIdxTo=%ld)", (long)seatIdxTo];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:[NSString stringWithFormat:@"Spam Throw Item = ON -> Unavailable (No staging throw API, seatIdxTo=%ld)", (long)seatIdxTo]];
}

- (void)stopForReason:(NSString *)reason {
    if (self.enabled) {
        self.enabled = NO;
        self.status = MiscFeatureStatusDisabled;
        self.detail = [NSString stringWithFormat:@"Stopped (%@)", reason ?: @"Reset"];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:[NSString stringWithFormat:@"Stopped Spam Throw Item: %@", reason ?: @"Reset"]];
    }
}

- (MiscFeatureStatus)evaluateThrowSequenceWithOwned:(BOOL)owned
                                           quantity:(NSInteger)quantity
                                    cooldownSeconds:(NSTimeInterval)cooldown
                                      targetSeatIdx:(NSInteger)seatIdxTo
                                        matchActive:(BOOL)matchActive
                                      networkOnline:(BOOL)online
                                     requestedCount:(NSInteger)count {
    if (!self.enabled) {
        self.status = MiscFeatureStatusDisabled;
        self.detail = @"Disabled";
        return self.status;
    }
    if (!online) {
        [self stopForReason:@"Network Offline"];
        self.status = MiscFeatureStatusError;
        return self.status;
    }
    if (!matchActive) {
        [self stopForReason:@"Match Inactive"];
        return self.status;
    }
    if (!owned || quantity <= 0) {
        self.status = MiscFeatureStatusError;
        self.detail = @"Error (Item not owned or zero inventory)";
        return self.status;
    }
    if (cooldown < 1.0) {
        self.status = MiscFeatureStatusError;
        self.detail = @"Error (Cooldown >= 1.0s enforced)";
        return self.status;
    }
    if (count <= 0 || count > 5) {
        self.status = MiscFeatureStatusError;
        self.detail = @"Error (Bounded max burst = 5)";
        return self.status;
    }
    self.status = MiscFeatureStatusUnavailable;
    self.detail = [NSString stringWithFormat:@"Unavailable (Validated locally seatIdxTo=%ld, count=%ld; awaiting staging SendThrowItem)", (long)seatIdxTo, (long)count];
    return self.status;
}

@end
