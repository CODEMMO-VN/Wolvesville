#import "HiddenRolesModels.h"

@implementation HiddenRolePlayerRecord

- (instancetype)init {
    self = [super init];
    if (self) {
        _playerId = @"";
        _displayName = @"Unknown";
        _roleId = @"";
        _roleDisplayName = @"Unknown";
        _faction = @"Unknown";
        _roleAbility = @"Unknown";
        _roleStatus = @"Unknown";
        _dataSource = @"None";
        _matchId = @"";
        _timestamp = [NSDate date];
        _isLocalPlayer = NO;
        _verificationStatus = HiddenRoleStatusUnknown;
    }
    return self;
}

+ (NSString *)labelForVerificationStatus:(HiddenRoleVerificationStatus)status {
    switch (status) {
        case HiddenRoleStatusVerified: return @"VERIFIED";
        case HiddenRoleStatusPending: return @"PENDING";
        case HiddenRoleStatusStale: return @"STALE";
        case HiddenRoleStatusError: return @"ERROR";
        case HiddenRoleStatusUnknown:
        default: return @"UNKNOWN";
    }
}

+ (NSString *)labelForMatchState:(HiddenRoleMatchState)state {
    switch (state) {
        case HiddenRoleMatchStateWaiting: return @"Waiting";
        case HiddenRoleMatchStateRolePick: return @"RolePick";
        case HiddenRoleMatchStateNight: return @"Night";
        case HiddenRoleMatchStateDay: return @"Day";
        case HiddenRoleMatchStateVoting: return @"Voting";
        case HiddenRoleMatchStateEnd: return @"End";
        case HiddenRoleMatchStateLobby:
        default: return @"Lobby";
    }
}

@end
