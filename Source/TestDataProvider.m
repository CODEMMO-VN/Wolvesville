#import "TestDataProvider.h"

@interface TestDataProvider ()
@property (nonatomic, strong) HiddenRolesLogger *logger;
@property (nonatomic, assign, readwrite) TestDataProviderStatus status;
@property (nonatomic, copy, readwrite) NSString *sourceName;
@property (nonatomic, copy, readwrite, nullable) NSString *lastErrorMessage;
@end

@implementation TestDataProvider

- (instancetype)initWithLogger:(HiddenRolesLogger *)logger {
    self = [super init];
    if (self) {
        _logger = logger;
        _status = TestDataProviderStatusUnavailable;
        _sourceName = @"Wolvesville Authorized Test Feed";
        _lastErrorMessage = nil;
    }
    return self;
}

- (NSString *)statusLabel {
    switch (self.status) {
        case TestDataProviderStatusAuthorized:
            return @"Authorized";
        case TestDataProviderStatusUnauthorized:
            return @"Unauthorized";
        case TestDataProviderStatusError:
            return @"Error";
        case TestDataProviderStatusUnavailable:
        default:
            return @"Unavailable";
    }
}

- (void)fetchAuthorizedTestSnapshotWithCompletion:(void (^)(NSString * _Nullable matchId, HiddenRoleMatchState state, NSArray<HiddenRolePlayerRecord *> * _Nullable records, NSError * _Nullable error))completion {
    // No unauthorized production memory scraping or fabricated roles:
    // Unless an authorized test feed is explicitly provisioned, report Unavailable and return empty records.
    self.status = TestDataProviderStatusUnavailable;
    self.lastErrorMessage = @"No authorized Wolvesville test data feed provisioned in this runtime.";
    [self.logger logEvent:@"Refresh requested: authorized test data feed is Unavailable (no simulated or guessed roles)."];

    if (completion) {
        completion(nil, HiddenRoleMatchStateLobby, @[], nil);
    }
}

@end
