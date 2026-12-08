#import "MatchStateTracker.h"

@interface MatchStateTracker ()
@property (nonatomic, copy, readwrite, nullable) NSString *currentMatchId;
@property (nonatomic, assign, readwrite) HiddenRoleMatchState currentState;
@property (nonatomic, assign, readwrite) BOOL isSessionActive;
@property (nonatomic, strong, readwrite, nullable) NSDate *sessionStartedAt;
@end

@implementation MatchStateTracker

- (instancetype)init {
    self = [super init];
    if (self) {
        _currentMatchId = nil;
        _currentState = HiddenRoleMatchStateLobby;
        _isSessionActive = NO;
        _sessionStartedAt = nil;
    }
    return self;
}

- (BOOL)updateMatchId:(nullable NSString *)matchId state:(HiddenRoleMatchState)state {
    NSString *trimmedId = [matchId stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    BOOL hasMatchId = (trimmedId.length > 0);
    BOOL matchChanged = NO;

    if (!hasMatchId) {
        if (self.currentMatchId != nil || self.isSessionActive) {
            matchChanged = YES;
        }
        self.currentMatchId = nil;
        self.currentState = HiddenRoleMatchStateLobby;
        self.isSessionActive = NO;
        self.sessionStartedAt = nil;
        return matchChanged;
    }

    if (self.currentMatchId == nil || ![self.currentMatchId isEqualToString:trimmedId]) {
        matchChanged = YES;
        self.currentMatchId = trimmedId;
        self.sessionStartedAt = [NSDate date];
    }

    self.currentState = state;
    self.isSessionActive = (state != HiddenRoleMatchStateLobby && state != HiddenRoleMatchStateEnd);
    return matchChanged;
}

- (void)resetSession {
    self.currentMatchId = nil;
    self.currentState = HiddenRoleMatchStateLobby;
    self.isSessionActive = NO;
    self.sessionStartedAt = nil;
}

- (NSString *)stateLabel {
    return [HiddenRolePlayerRecord labelForMatchState:self.currentState];
}

@end
