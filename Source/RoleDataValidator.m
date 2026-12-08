#import "RoleDataValidator.h"

@implementation RoleDataValidator

- (instancetype)initWithMaxAgeSeconds:(NSTimeInterval)maxAgeSeconds {
    self = [super init];
    if (self) {
        _maxAgeSeconds = maxAgeSeconds > 0 ? maxAgeSeconds : 30.0;
    }
    return self;
}

- (HiddenRolePlayerRecord *)validateRecord:(HiddenRolePlayerRecord *)record
                           expectedMatchId:(NSString *)expectedMatchId
                                       now:(NSDate *)now {
    if (!record || record.playerId.length == 0 || record.matchId.length == 0) {
        HiddenRolePlayerRecord *err = [[HiddenRolePlayerRecord alloc] init];
        err.verificationStatus = HiddenRoleStatusError;
        err.dataSource = record ? record.dataSource : @"Invalid";
        return err;
    }

    if (expectedMatchId.length > 0 && ![record.matchId isEqualToString:expectedMatchId]) {
        record.verificationStatus = HiddenRoleStatusStale;
        return record;
    }

    if (record.verificationStatus == HiddenRoleStatusServerProtected) {
        record.roleDisplayName = @"Unknown";
        return record;
    }

    if (record.roleId.length == 0 || [record.roleDisplayName isEqualToString:@"Unknown"]) {
        // Never promote UNKNOWN to VERIFIED by inference.
        record.verificationStatus = HiddenRoleStatusUnknown;
        return record;
    }

    NSTimeInterval age = [now timeIntervalSinceDate:record.timestamp];
    if (age > self.maxAgeSeconds || age < -5.0) {
        record.verificationStatus = HiddenRoleStatusStale;
        return record;
    }

    return record;
}

@end
