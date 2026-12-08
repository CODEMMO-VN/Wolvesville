#import "HiddenRolesPresenter.h"

@implementation HiddenRolesDashboardViewModel
@end

@interface HiddenRolesPresenter ()
@property (nonatomic, strong) NSDateFormatter *timeFormatter;
@end

@implementation HiddenRolesPresenter

- (instancetype)init {
    self = [super init];
    if (self) {
        _timeFormatter = [[NSDateFormatter alloc] init];
        _timeFormatter.dateFormat = @"HH:mm:ss";
    }
    return self;
}

- (HiddenRolesDashboardViewModel *)buildDashboardWithMatchTracker:(MatchStateTracker *)tracker
                                                         provider:(TestDataProvider *)provider
                                                          records:(NSArray<HiddenRolePlayerRecord *> *)records
                                                      lastUpdated:(nullable NSDate *)lastUpdated {
    HiddenRolesDashboardViewModel *vm = [[HiddenRolesDashboardViewModel alloc] init];
    vm.sessionStatusText = tracker.isSessionActive ? @"Active" : @"Inactive";
    vm.matchIdText = (tracker.currentMatchId.length > 0) ? tracker.currentMatchId : @"None";
    vm.matchStateText = [tracker stateLabel];
    vm.dataSourceStatusText = [provider statusLabel];

    NSUInteger verifiedCount = 0;
    NSUInteger unknownCount = 0;
    for (HiddenRolePlayerRecord *record in records) {
        if (record.verificationStatus == HiddenRoleStatusVerified) {
            verifiedCount++;
        } else if (record.verificationStatus == HiddenRoleStatusUnknown) {
            unknownCount++;
        }
    }

    vm.playerCountText = [NSString stringWithFormat:@"%lu", (unsigned long)records.count];
    vm.verifiedCountText = [NSString stringWithFormat:@"%lu", (unsigned long)verifiedCount];
    vm.unknownCountText = [NSString stringWithFormat:@"%lu", (unsigned long)unknownCount];
    vm.lastUpdatedText = lastUpdated ? [self.timeFormatter stringFromDate:lastUpdated] : @"Never";

    if (provider.lastErrorMessage.length > 0) {
        vm.diagnosticsSummaryText = [NSString stringWithFormat:@"Source: %@ (%@) - %@",
                                     provider.sourceName,
                                     vm.dataSourceStatusText,
                                     provider.lastErrorMessage];
    } else {
        vm.diagnosticsSummaryText = [NSString stringWithFormat:@"Source: %@ (%@)",
                                     provider.sourceName,
                                     vm.dataSourceStatusText];
    }
    return vm;
}

- (NSString *)formatRowTitleForRecord:(HiddenRolePlayerRecord *)record {
    NSString *name = (record.displayName.length > 0) ? record.displayName : (record.playerId ?: @"Unknown");
    return record.isLocalPlayer ? [NSString stringWithFormat:@"%@ [YOU]", name] : name;
}

- (NSString *)formatRowSubtitleForRecord:(HiddenRolePlayerRecord *)record {
    NSString *role = (record.roleDisplayName.length > 0) ? record.roleDisplayName : @"Unknown";
    if (record.verificationStatus == HiddenRoleStatusUnknown) {
        return @"Unknown";
    }
    return role;
}

- (NSString *)formatDetailTextForRecord:(nullable HiddenRolePlayerRecord *)record {
    if (!record) {
        return @"Select a player from the list to inspect role details.\nNo authorized role data is inferred or simulated.";
    }
    NSString *status = [HiddenRolePlayerRecord labelForVerificationStatus:record.verificationStatus];
    NSString *ts = record.timestamp ? [self.timeFormatter stringFromDate:record.timestamp] : @"N/A";
    return [NSString stringWithFormat:
            @"Player: %@ (%@)\n"
            @"Account: %@\n"
            @"Hidden Role: %@ (%@)\n"
            @"Team/Faction: %@\n"
            @"Role Ability: %@\n"
            @"Role Status: %@\n"
            @"Verification: %@\n"
            @"Source: %@ | Match: %@ | %@",
            record.displayName ?: @"Unknown",
            record.playerId ?: @"-",
            record.isLocalPlayer ? @"Current Account" : @"Other Player",
            record.roleDisplayName ?: @"Unknown",
            record.roleId ?: @"unknown",
            record.faction ?: @"Unknown",
            record.roleAbility ?: @"Unknown",
            record.roleStatus ?: @"Unknown",
            status,
            record.dataSource ?: @"None",
            record.matchId ?: @"None",
            ts];
}

- (NSString *)exportReportTextWithDashboard:(HiddenRolesDashboardViewModel *)dashboard
                                    records:(NSArray<HiddenRolePlayerRecord *> *)records {
    NSMutableString *out = [NSMutableString string];
    [out appendString:@"=== HIDDEN ROLES TEST REPORT ===\n"];
    [out appendFormat:@"Session: %@\n", dashboard.sessionStatusText ?: @"Inactive"];
    [out appendFormat:@"Match ID: %@\n", dashboard.matchIdText ?: @"None"];
    [out appendFormat:@"Match State: %@\n", dashboard.matchStateText ?: @"Lobby"];
    [out appendFormat:@"Data Source: %@\n", dashboard.dataSourceStatusText ?: @"Unavailable"];
    [out appendFormat:@"Players: %@ (Verified: %@, Unknown: %@)\n",
     dashboard.playerCountText ?: @"0",
     dashboard.verifiedCountText ?: @"0",
     dashboard.unknownCountText ?: @"0"];
    [out appendFormat:@"Last Updated: %@\n", dashboard.lastUpdatedText ?: @"Never"];
    [out appendFormat:@"Diagnostics: %@\n", dashboard.diagnosticsSummaryText ?: @"-"];
    [out appendString:@"\n--- Players ---\n"];
    if (records.count == 0) {
        [out appendString:@"(No player records available)\n"];
    } else {
        for (HiddenRolePlayerRecord *record in records) {
            [out appendFormat:@"- %@ | %@ | %@ | %@\n",
             record.displayName ?: record.playerId ?: @"-",
             record.roleDisplayName ?: @"Unknown",
             record.faction ?: @"Unknown",
             [HiddenRolePlayerRecord labelForVerificationStatus:record.verificationStatus]];
        }
    }
    return [out copy];
}

@end
