#import "ShowAllPlayerRolesController.h"
#import "Il2CppRuntimeBridge.h"

@interface ShowAllPlayerRolesController ()
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSMutableDictionary *> *trackedCards;
@property (nonatomic, assign, readwrite) NSUInteger activeCardIndicatorCount;
@property (nonatomic, copy, readwrite) NSString *lastSyncSummary;
@end

@implementation ShowAllPlayerRolesController

+ (instancetype)sharedController {
    static ShowAllPlayerRolesController *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[ShowAllPlayerRolesController alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _trackedCards = [NSMutableDictionary dictionary];
        _activeCardIndicatorCount = 0;
        _lastSyncSummary = @"Card Display: Idle";
    }
    return self;
}

+ (int32_t)roleCodeForRoleIdentifier:(nullable NSString *)roleNameOrId {
    if (roleNameOrId.length == 0) return 0;
    NSString *key = [[roleNameOrId stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] lowercaseString];
    if (key.length == 0 || [key isEqualToString:@"unknown"] || [key isEqualToString:@"none"]) {
        return 0;
    }

    static NSDictionary<NSString *, NSNumber *> *map = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        // GameRole.RoleCode (TypeDefIndex 5987, 5.40.1196)
        map = @{
            @"werewolf": @2, @"killer": @3, @"fool": @4, @"seer": @5,
            @"auraseer": @6, @"hunter": @7, @"bodyguard": @8, @"jailer": @9,
            @"mayor": @10, @"cursed": @11, @"medium": @12, @"moonlady": @13,
            @"werewolfshaman": @14, @"priest": @15, @"villager": @16, @"werewolfrevenge": @17,
            @"detective": @18, @"witch": @19, @"silencer": @20, @"gunner": @21,
            @"cupid": @22, @"werewolfseer": @23, @"clone": @24, @"headhunter": @25,
            @"augur": @26, @"werewolfleader": @27, @"vampire": @28, @"armorman": @29,
            @"gravedigger": @30, @"santaclaus": @31, @"werewolfillusion": @32, @"werewolfassassin": @33,
            @"littlegirl": @34, @"protector": @35, @"bomber": @36, @"werewolfanesthetic": @37,
            @"angel": @38, @"identityrobber": @39, @"blackreaper": @40, @"whitereaper": @41,
            @"lawyer": @42, @"werewolfmist": @43, @"blaster": @44, @"talker": @45,
            @"werewolfinfected": @46, @"beasttamer": @47, @"inspector": @48, @"werewolflinked": @49,
            @"soul": @50, @"pumpkinjack": @51, @"reaper": @40
        };
    });

    NSNumber *n = map[key];
    if (n) return [n intValue];
    NSInteger numeric = [key integerValue];
    return (numeric > 1 && numeric <= 51) ? (int32_t)numeric : 0;
}

- (void)applyWithEnabled:(BOOL)enabled
                 matchId:(nullable NSString *)matchId
              matchState:(HiddenRoleMatchState)matchState
                 records:(NSArray<HiddenRolePlayerRecord *> *)records {
    if (!enabled ||
        matchId.length == 0 ||
        matchState == HiddenRoleMatchStateLobby ||
        matchState == HiddenRoleMatchStateEnd) {
        [self clearAllCardIndicators];
        return;
    }

    NSMutableDictionary<NSString *, NSNumber *> *authorizedRoles = [NSMutableDictionary dictionary];
    for (HiddenRolePlayerRecord *rec in records) {
        if (rec.verificationStatus != HiddenRoleStatusVerified || rec.playerId.length == 0) {
            continue;
        }
        int32_t code = [ShowAllPlayerRolesController roleCodeForRoleIdentifier:rec.roleId];
        if (code <= 1) {
            code = [ShowAllPlayerRolesController roleCodeForRoleIdentifier:rec.roleDisplayName];
        }
        if (code > 1) {
            authorizedRoles[rec.playerId] = @(code);
        }
    }

    NSUInteger active = [[Il2CppRuntimeBridge sharedBridge] applyPlayerCardRoleIndicatorsWithAuthorizedRoles:authorizedRoles
                                                                                                 trackedCards:self.trackedCards];
    self.activeCardIndicatorCount = active;
    self.lastSyncSummary = [NSString stringWithFormat:@"Card Display: ON (%lu active, %lu authorized)",
                            (unsigned long)active, (unsigned long)authorizedRoles.count];
}

- (void)clearAllCardIndicators {
    [[Il2CppRuntimeBridge sharedBridge] clearTrackedPlayerCardRoleIndicators:self.trackedCards];
    self.activeCardIndicatorCount = 0;
    self.lastSyncSummary = @"Card Display: OFF (Restored)";
}

@end
