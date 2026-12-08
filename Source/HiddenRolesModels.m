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
        case HiddenRoleStatusServerProtected: return @"SERVER_PROTECTED";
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

+ (NSString *)roleNameForGangCodeValue:(id _Nullable)gangCodeValue {
    if ([gangCodeValue isKindOfClass:[NSNumber class]]) {
        switch ([gangCodeValue integerValue]) {
            case 2: return @"Villager";
            case 3: return @"Werewolf";
            case 4: return @"Killer";
            case 5: return @"Fool";
            case 6: return @"Cupid";
            case 7: return @"HeadHunter";
            case 8: return @"Augur";
            case 9: return @"Vampire";
            case 10: return @"ArmorMan";
            case 11: return @"Bomber";
            case 12: return @"Reaper";
            case 13: return @"Inspector";
            default: return @"Unknown";
        }
    }
    if ([gangCodeValue isKindOfClass:[NSString class]]) {
        NSString *trimmed = [(NSString *)gangCodeValue stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (trimmed.length == 0 || [trimmed caseInsensitiveCompare:@"None"] == NSOrderedSame) {
            return @"Unknown";
        }
        return trimmed; // Extensible for any new role added by game updates
    }
    return @"Unknown";
}

@end
