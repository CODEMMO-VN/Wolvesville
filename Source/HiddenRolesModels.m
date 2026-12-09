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

+ (NSString *)roleNameForRoleCode:(int32_t)roleCode {
    switch (roleCode) {
        case 2: return @"Werewolf";
        case 3: return @"Killer";
        case 4: return @"Fool";
        case 5: return @"Seer";
        case 6: return @"AuraSeer";
        case 7: return @"Hunter";
        case 8: return @"Bodyguard";
        case 9: return @"Jailer";
        case 10: return @"Mayor";
        case 11: return @"Cursed";
        case 12: return @"Medium";
        case 13: return @"MoonLady";
        case 14: return @"WerewolfShaman";
        case 15: return @"Priest";
        case 16: return @"Villager";
        case 17: return @"WerewolfRevenge";
        case 18: return @"Detective";
        case 19: return @"Witch";
        case 20: return @"Silencer";
        case 21: return @"Gunner";
        case 22: return @"Cupid";
        case 23: return @"WerewolfSeer";
        case 24: return @"Clone";
        case 25: return @"HeadHunter";
        case 26: return @"Augur";
        case 27: return @"WerewolfLeader";
        case 28: return @"Vampire";
        case 29: return @"ArmorMan";
        case 30: return @"GraveDigger";
        case 31: return @"SantaClaus";
        case 32: return @"WerewolfIllusion";
        case 33: return @"WerewolfAssassin";
        case 34: return @"LittleGirl";
        case 35: return @"Protector";
        case 36: return @"Bomber";
        case 37: return @"WerewolfAnesthetic";
        case 38: return @"Angel";
        case 39: return @"IdentityRobber";
        case 40: return @"BlackReaper";
        case 41: return @"WhiteReaper";
        case 42: return @"Lawyer";
        case 43: return @"WerewolfMist";
        case 44: return @"Blaster";
        case 45: return @"Talker";
        case 46: return @"WerewolfInfected";
        case 47: return @"BeastTamer";
        case 48: return @"Inspector";
        case 49: return @"WerewolfLinked";
        case 50: return @"Soul";
        case 51: return @"PumpkinJack";
        default: return @"Unknown";
    }
}

@end
