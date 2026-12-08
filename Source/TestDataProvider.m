#import "TestDataProvider.h"
#import "Il2CppRuntimeBridge.h"

@interface TestDataProvider ()
@property (nonatomic, strong) HiddenRolesLogger *logger;
@property (nonatomic, assign, readwrite) TestDataProviderStatus status;
@property (nonatomic, copy, readwrite) NSString *sourceName;
@property (nonatomic, copy, readwrite, nullable) NSString *lastErrorMessage;
@property (nonatomic, strong) NSURLSession *urlSession;
@end

@implementation TestDataProvider

- (instancetype)initWithLogger:(HiddenRolesLogger *)logger {
    self = [super init];
    if (self) {
        _logger = logger;
        _status = TestDataProviderStatusUnavailable;
        _sourceName = @"Wolvesville Authorized Test Feed";
        _lastErrorMessage = nil;
        NSURLSessionConfiguration *cfg = [NSURLSessionConfiguration ephemeralSessionConfiguration];
        cfg.timeoutIntervalForRequest = 8.0;
        cfg.timeoutIntervalForResource = 12.0;
        _urlSession = [NSURLSession sessionWithConfiguration:cfg];

        NSString *plistURL = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"WolvesvilleAuthorizedTestFeedURL"];
        if ([plistURL isKindOfClass:[NSString class]] && plistURL.length > 0) {
            _authorizedFeedURLString = [plistURL copy];
        } else {
            NSString *defaultsURL = [[NSUserDefaults standardUserDefaults] stringForKey:@"HiddenRolesAuthorizedFeedURL"];
            _authorizedFeedURLString = (defaultsURL.length > 0) ? [defaultsURL copy] : nil;
        }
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

- (HiddenRoleMatchState)matchStateFromString:(nullable NSString *)raw {
    if (![raw isKindOfClass:[NSString class]]) return HiddenRoleMatchStateLobby;
    NSString *lower = [raw lowercaseString];
    if ([lower isEqualToString:@"waiting"]) return HiddenRoleMatchStateWaiting;
    if ([lower isEqualToString:@"rolepick"]) return HiddenRoleMatchStateRolePick;
    if ([lower isEqualToString:@"night"]) return HiddenRoleMatchStateNight;
    if ([lower isEqualToString:@"day"]) return HiddenRoleMatchStateDay;
    if ([lower isEqualToString:@"voting"]) return HiddenRoleMatchStateVoting;
    if ([lower isEqualToString:@"end"]) return HiddenRoleMatchStateEnd;
    return HiddenRoleMatchStateLobby;
}

- (nullable NSArray<HiddenRolePlayerRecord *> *)parseAuthorizedSnapshotDictionary:(NSDictionary *)json
                                                                      outMatchId:(NSString * _Nullable * _Nullable)outMatchId
                                                                        outState:(HiddenRoleMatchState *)outState {
    if (![json isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    NSString *matchId = [json[@"matchId"] isKindOfClass:[NSString class]] ? json[@"matchId"] : nil;
    if (outMatchId) *outMatchId = matchId;
    if (outState) *outState = [self matchStateFromString:json[@"matchState"]];

    NSArray *rawPlayers = [json[@"players"] isKindOfClass:[NSArray class]] ? json[@"players"] : nil;
    if (!rawPlayers) {
        return @[];
    }

    NSMutableArray<HiddenRolePlayerRecord *> *records = [NSMutableArray arrayWithCapacity:rawPlayers.count];
    for (id item in rawPlayers) {
        if (![item isKindOfClass:[NSDictionary class]]) continue;
        NSDictionary *p = (NSDictionary *)item;
        HiddenRolePlayerRecord *rec = [[HiddenRolePlayerRecord alloc] init];
        rec.playerId = [p[@"playerId"] isKindOfClass:[NSString class]] ? p[@"playerId"] : @"";
        rec.displayName = [p[@"displayName"] isKindOfClass:[NSString class]] ? p[@"displayName"] : @"Unknown";
        rec.roleId = [p[@"roleId"] isKindOfClass:[NSString class]] ? p[@"roleId"] : @"";
        id rawRoleName = p[@"roleDisplayName"] ?: p[@"gangCode"];
        rec.roleDisplayName = [HiddenRolePlayerRecord roleNameForGangCodeValue:rawRoleName];
        if (rec.roleId.length == 0 && ![rec.roleDisplayName isEqualToString:@"Unknown"]) {
            rec.roleId = [rec.roleDisplayName lowercaseString];
        }
        rec.faction = [p[@"faction"] isKindOfClass:[NSString class]] ? p[@"faction"] : @"Unknown";
        rec.roleAbility = ([p[@"roleAbility"] isKindOfClass:[NSString class]] && [p[@"roleAbility"] length] > 0) ? p[@"roleAbility"] : @"Unknown";
        rec.roleStatus = ([p[@"roleStatus"] isKindOfClass:[NSString class]] && [p[@"roleStatus"] length] > 0) ? p[@"roleStatus"] : @"Unknown";
        rec.dataSource = self.sourceName;
        rec.matchId = matchId ?: @"";
        rec.timestamp = [NSDate date];
        rec.isLocalPlayer = [p[@"isLocalPlayer"] respondsToSelector:@selector(boolValue)] ? [p[@"isLocalPlayer"] boolValue] : NO;
        rec.verificationStatus = (rec.roleId.length > 0 && ![rec.roleDisplayName isEqualToString:@"Unknown"])
            ? HiddenRoleStatusVerified
            : HiddenRoleStatusUnknown;
        [records addObject:rec];
    }
    return [records copy];
}

- (void)fetchAuthorizedTestSnapshotWithCompletion:(void (^)(NSString * _Nullable matchId, HiddenRoleMatchState state, NSArray<HiddenRolePlayerRecord *> * _Nullable records, NSError * _Nullable error))completion {
    // Strictly never scrape production memory or fabricate roles.
    // Only query an explicitly configured HTTPS authorized test feed URL.
    NSURL *url = (self.authorizedFeedURLString.length > 0) ? [NSURL URLWithString:self.authorizedFeedURLString] : nil;
    if (!url || ![url.scheme.lowercaseString isEqualToString:@"https"]) {
        Il2CppLiveMatchSnapshot *snap = [[Il2CppRuntimeBridge sharedBridge] captureLiveMatchSnapshot];
        if (snap.il2cppLoaded) {
            self.status = TestDataProviderStatusAuthorized;
            self.sourceName = snap.inMatch ? @"IL2CPP Live Match Runtime" : @"IL2CPP Lobby Runtime";
            self.lastErrorMessage = snap.diagnosticDetail;
            [self.logger logEvent:snap.diagnosticDetail ?: @"IL2CPP snapshot captured"];
            if (completion) {
                completion(snap.matchId, snap.matchState, snap.players ?: @[], nil);
            }
            return;
        }
        self.status = TestDataProviderStatusUnavailable;
        self.lastErrorMessage = snap.diagnosticDetail ?: @"UnityFramework IL2CPP runtime unavailable.";
        [self.logger logEvent:@"Refresh requested: IL2CPP runtime & test feed Unavailable."];
        if (completion) {
            completion(nil, HiddenRoleMatchStateLobby, @[], nil);
        }
        return;
    }

    __weak typeof(self) weakSelf = self;
    NSURLSessionDataTask *task = [self.urlSession dataTaskWithURL:url completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;

        if (error) {
            strongSelf.status = TestDataProviderStatusError;
            strongSelf.lastErrorMessage = error.localizedDescription ?: @"Network interruption";
            [strongSelf.logger logError:[NSString stringWithFormat:@"Authorized feed network error: %@", strongSelf.lastErrorMessage]];
            if (completion) completion(nil, HiddenRoleMatchStateLobby, @[], error);
            return;
        }

        NSHTTPURLResponse *http = [response isKindOfClass:[NSHTTPURLResponse class]] ? (NSHTTPURLResponse *)response : nil;
        if (http && (http.statusCode == 401 || http.statusCode == 403)) {
            strongSelf.status = TestDataProviderStatusUnauthorized;
            strongSelf.lastErrorMessage = [NSString stringWithFormat:@"HTTP %ld Unauthorized", (long)http.statusCode];
            [strongSelf.logger logError:strongSelf.lastErrorMessage];
            if (completion) completion(nil, HiddenRoleMatchStateLobby, @[], nil);
            return;
        }
        if (http && http.statusCode >= 400) {
            strongSelf.status = TestDataProviderStatusError;
            strongSelf.lastErrorMessage = [NSString stringWithFormat:@"HTTP %ld Error", (long)http.statusCode];
            [strongSelf.logger logError:strongSelf.lastErrorMessage];
            if (completion) completion(nil, HiddenRoleMatchStateLobby, @[], nil);
            return;
        }

        NSError *jsonErr = nil;
        id obj = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:&jsonErr] : nil;
        if (jsonErr || ![obj isKindOfClass:[NSDictionary class]]) {
            strongSelf.status = TestDataProviderStatusError;
            strongSelf.lastErrorMessage = @"Invalid JSON response from test feed";
            [strongSelf.logger logError:strongSelf.lastErrorMessage];
            if (completion) completion(nil, HiddenRoleMatchStateLobby, @[], jsonErr);
            return;
        }

        NSString *matchId = nil;
        HiddenRoleMatchState state = HiddenRoleMatchStateLobby;
        NSArray<HiddenRolePlayerRecord *> *records = [strongSelf parseAuthorizedSnapshotDictionary:(NSDictionary *)obj
                                                                                        outMatchId:&matchId
                                                                                          outState:&state];
        strongSelf.status = TestDataProviderStatusAuthorized;
        strongSelf.lastErrorMessage = nil;
        [strongSelf.logger logEvent:[NSString stringWithFormat:@"Fetched %lu authorized test records.", (unsigned long)records.count]];
        if (completion) {
            completion(matchId, state, records ?: @[], nil);
        }
    }];
    [task resume];
}

@end
