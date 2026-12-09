#import "MiscManager.h"

@interface MiscManager ()
@property (nonatomic, strong, readwrite) MiscSettings *settings;
@property (nonatomic, strong, readwrite) MiscThrowItemController *throwItemController;
@end

@implementation MiscManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _settings = [[MiscSettings alloc] init];
        _throwItemController = [[MiscThrowItemController alloc] init];
        [_throwItemController applyEnabled:_settings.spamThrowEnabled targetSeatIdx:_settings.throwTargetSeatIndex];
    }
    return self;
}

- (void)setThrowTargetSeatIndex:(NSInteger)seatIdxTo {
    self.settings.throwTargetSeatIndex = seatIdxTo;
    if (self.throwItemController.enabled) {
        [self.throwItemController applyEnabled:YES targetSeatIdx:self.settings.throwTargetSeatIndex];
    }
}

- (void)setSpamThrowEnabled:(BOOL)enabled {
    self.settings.spamThrowEnabled = enabled;
    [self.throwItemController applyEnabled:enabled targetSeatIdx:self.settings.throwTargetSeatIndex];
}

- (ThrowItemDiagnosticCode)runThrowDiagnosticAndExecute:(BOOL)execute {
    return [self.throwItemController runDiagnosticWithTargetSeat:self.settings.throwTargetSeatIndex
                                          executeAuthorizedThrow:execute];
}

- (void)stopActiveTestsForReason:(NSString *)reason {
    self.settings.spamThrowEnabled = NO;
    [self.throwItemController stopForReason:reason];
}

- (NSString *)summaryStatusText {
    return [NSString stringWithFormat:@"[%@] %@",
            [MiscModels labelForDiagnosticCode:self.throwItemController.lastDiagnosticCode],
            self.throwItemController.detail ?: @"Idle"];
}

@end
