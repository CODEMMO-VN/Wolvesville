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

@end
