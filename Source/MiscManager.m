#import "MiscManager.h"

@interface MiscManager ()
@property (nonatomic, strong, readwrite) MiscSettings *settings;
@property (nonatomic, strong, readwrite) MiscVoiceWhenDeadController *voiceDeadController;
@property (nonatomic, strong, readwrite) MiscVoiceWhenMutedController *voiceMutedController;
@property (nonatomic, strong, readwrite) MiscIdxToController *idxToController;
@property (nonatomic, strong, readwrite) MiscThrowItemController *throwItemController;
@end

@implementation MiscManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _settings = [[MiscSettings alloc] init];
        _voiceDeadController = [[MiscVoiceWhenDeadController alloc] init];
        _voiceMutedController = [[MiscVoiceWhenMutedController alloc] init];
        _idxToController = [[MiscIdxToController alloc] init];
        _throwItemController = [[MiscThrowItemController alloc] init];

        [_voiceDeadController applyEnabled:_settings.voiceWhenDeadEnabled];
        [_voiceMutedController applyEnabled:_settings.voiceWhenMutedEnabled];
        [_idxToController updateSeatIdxTo:_settings.idxToSeatIndex];
        [_throwItemController applyEnabled:_settings.spamThrowEnabled targetSeatIdx:_idxToController.seatIdxTo];
    }
    return self;
}

- (void)setVoiceWhenDeadEnabled:(BOOL)enabled {
    self.settings.voiceWhenDeadEnabled = enabled;
    [self.voiceDeadController applyEnabled:enabled];
}

- (void)setVoiceWhenMutedEnabled:(BOOL)enabled {
    self.settings.voiceWhenMutedEnabled = enabled;
    [self.voiceMutedController applyEnabled:enabled];
}

- (void)setIdxToSeatIndex:(NSInteger)seatIdxTo {
    NSInteger clamped = [self.idxToController updateSeatIdxTo:seatIdxTo];
    self.settings.idxToSeatIndex = clamped;
    if (self.throwItemController.enabled) {
        [self.throwItemController applyEnabled:YES targetSeatIdx:clamped];
    }
}

- (void)setSpamThrowEnabled:(BOOL)enabled {
    self.settings.spamThrowEnabled = enabled;
    [self.throwItemController applyEnabled:enabled targetSeatIdx:self.idxToController.seatIdxTo];
}

- (void)stopActiveTestsForReason:(NSString *)reason {
    self.settings.spamThrowEnabled = NO;
    [self.throwItemController stopForReason:reason];
}

- (NSString *)summaryStatusText {
    return [NSString stringWithFormat:@"VoiceDead: %@ | VoiceMute: %@ | Throw: %@",
            [MiscModels labelForStatus:self.voiceDeadController.status],
            [MiscModels labelForStatus:self.voiceMutedController.status],
            [MiscModels labelForStatus:self.throwItemController.status]];
}

@end
