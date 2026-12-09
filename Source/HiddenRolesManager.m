#import "HiddenRolesManager.h"
#import "ShowAllPlayerRolesController.h"
#import "ToolkitDebugManager.h"

@interface HiddenRolesManager ()
@property (nonatomic, strong, readwrite) MatchStateTracker *matchTracker;
@property (nonatomic, strong, readwrite) TestDataProvider *dataProvider;
@property (nonatomic, strong, readwrite) RoleDataValidator *validator;
@property (nonatomic, strong, readwrite) PlayerRoleRepository *repository;
@property (nonatomic, strong, readwrite) HiddenRolesPresenter *presenter;
@property (nonatomic, strong, readwrite) HiddenRolesLogger *logger;
@property (nonatomic, strong, readwrite, nullable) NSDate *lastUpdated;
@property (atomic, assign) BOOL isRefreshing;
@end

@implementation HiddenRolesManager

+ (instancetype)sharedManager {
    static HiddenRolesManager *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[HiddenRolesManager alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _logger = [[HiddenRolesLogger alloc] init];
        _matchTracker = [[MatchStateTracker alloc] init];
        _dataProvider = [[TestDataProvider alloc] initWithLogger:_logger];
        _validator = [[RoleDataValidator alloc] initWithMaxAgeSeconds:120.0];
        _repository = [[PlayerRoleRepository alloc] init];
        _presenter = [[HiddenRolesPresenter alloc] init];
        _showAllPlayerRoles = NO;
        _selectedPlayerId = nil;
        _searchQuery = nil;
        _lastUpdated = nil;
    }
    return self;
}

- (void)setShowAllPlayerRoles:(BOOL)showAllPlayerRoles {
    _showAllPlayerRoles = showAllPlayerRoles;
    if (showAllPlayerRoles) {
        __weak typeof(self) weakSelf = self;
        [[ShowAllPlayerRolesController sharedController] startLiveSyncWithTickBlock:^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf || !strongSelf.showAllPlayerRoles) {
                [[ShowAllPlayerRolesController sharedController] stopLiveSync];
                return;
            }
            [strongSelf refreshTestDataWithCompletion:nil];
        }];
        [self refreshTestDataWithCompletion:nil];
    } else {
        [[ShowAllPlayerRolesController sharedController] clearAllCardIndicators];
    }
    [self.logger logEvent:(showAllPlayerRoles ? @"Show All Player Roles = ON (In-game card sync active)" : @"Show All Player Roles = OFF (Card badges restored)")];
}

- (void)refreshTestDataWithCompletion:(nullable void (^)(void))completion {
    if (!self.showAllPlayerRoles) {
        [self.logger logEvent:@"Refresh skipped: Show All Player Roles is OFF."];
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), completion);
        }
        return;
    }
    if (self.isRefreshing) {
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), completion);
        }
        return;
    }
    self.isRefreshing = YES;
    __weak typeof(self) weakSelf = self;
    [self.dataProvider fetchAuthorizedTestSnapshotWithCompletion:^(NSString * _Nullable matchId, HiddenRoleMatchState state, NSArray<HiddenRolePlayerRecord *> * _Nullable records, NSError * _Nullable error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) {
            return;
        }
        strongSelf.isRefreshing = NO;
        if (error) {
            [strongSelf.logger logError:[NSString stringWithFormat:@"Refresh failed: %@", error.localizedDescription ?: @"Unknown error"]];
        }

        BOOL matchChanged = [strongSelf.matchTracker updateMatchId:matchId state:state];
        if (matchChanged) {
            [strongSelf.repository beginMatchSession:strongSelf.matchTracker.currentMatchId ?: @""];
            strongSelf.selectedPlayerId = nil;
        }

        if (state == HiddenRoleMatchStateEnd) {
            [strongSelf.repository clearAll];
            strongSelf.selectedPlayerId = nil;
            [[ShowAllPlayerRolesController sharedController] restoreCardIndicatorsOnMatchEnd];
            if (strongSelf.onMatchEnded) {
                dispatch_async(dispatch_get_main_queue(), strongSelf.onMatchEnded);
            }
        } else if (strongSelf.matchTracker.currentMatchId.length > 0) {
            NSDate *now = [NSDate date];
            NSMutableArray<HiddenRolePlayerRecord *> *validated = [NSMutableArray arrayWithCapacity:records.count];
            for (HiddenRolePlayerRecord *raw in records) {
                HiddenRolePlayerRecord *checked = [strongSelf.validator validateRecord:raw
                                                                       expectedMatchId:strongSelf.matchTracker.currentMatchId
                                                                                   now:now];
                [validated addObject:checked];
            }
            [strongSelf.repository replaceRecords:validated forMatchId:strongSelf.matchTracker.currentMatchId];
            [[ShowAllPlayerRolesController sharedController] applyWithEnabled:strongSelf.showAllPlayerRoles
                                                                      matchId:strongSelf.matchTracker.currentMatchId
                                                                   matchState:strongSelf.matchTracker.currentState
                                                                      records:validated];
        } else if (matchChanged) {
            [strongSelf.repository clearAll];
            [[ShowAllPlayerRolesController sharedController] restoreCardIndicatorsOnMatchEnd];
        } else {
            [[ShowAllPlayerRolesController sharedController] applyWithEnabled:strongSelf.showAllPlayerRoles
                                                                      matchId:strongSelf.matchTracker.currentMatchId
                                                                   matchState:strongSelf.matchTracker.currentState
                                                                      records:[strongSelf.repository allRecords]];
        }

        strongSelf.lastUpdated = [NSDate date];
        NSString *roleCode = (error != nil) ? @"ROLE_FETCH_ERROR" : (strongSelf.matchTracker.currentMatchId.length == 0 ? @"LOBBY_IDLE" : @"ROLES_SYNCED");
        [[ToolkitDebugManager sharedManager] recordModule:@"Show All Player Roles"
                                                component:@"HiddenRolesManager"
                                                   method:@"refreshTestDataWithCompletion:"
                                                 category:@"ROLES"
                                                     code:roleCode
                                                 severity:(error ? ToolkitDiagnosticSeverityError : ToolkitDiagnosticSeverityInfo)
                                             runtimeState:strongSelf.dataProvider.statusLabel ?: @"Unavailable"
                                               matchState:[HiddenRolePlayerRecord labelForMatchState:state]
                                                   result:[NSString stringWithFormat:@"cards=%lu", (unsigned long)[ShowAllPlayerRolesController sharedController].activeCardIndicatorCount]
                                             errorDetails:error ? error.localizedDescription : nil];
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), completion);
        }
    }];
}

- (void)clearTestSession {
    [self.matchTracker resetSession];
    [self.repository clearAll];
    [[ShowAllPlayerRolesController sharedController] clearAllCardIndicators];
    self.selectedPlayerId = nil;
    self.searchQuery = nil;
    self.lastUpdated = [NSDate date];
    [self.logger logEvent:@"Test session cleared manually."];
}

- (HiddenRolesDashboardViewModel *)currentDashboard {
    NSArray<HiddenRolePlayerRecord *> *all = [self.repository allRecords];
    return [self.presenter buildDashboardWithMatchTracker:self.matchTracker
                                                 provider:self.dataProvider
                                                  records:all
                                              lastUpdated:self.lastUpdated];
}

- (NSArray<HiddenRolePlayerRecord *> *)visibleRecords {
    if (!self.showAllPlayerRoles) {
        return @[];
    }
    return [self.repository filteredRecordsWithQuery:self.searchQuery];
}

- (nullable HiddenRolePlayerRecord *)selectedRecord {
    if (!self.showAllPlayerRoles || self.selectedPlayerId.length == 0) {
        return nil;
    }
    for (HiddenRolePlayerRecord *record in [self.repository allRecords]) {
        if ([record.playerId isEqualToString:self.selectedPlayerId]) {
            return record;
        }
    }
    return nil;
}

- (NSString *)exportReport {
    HiddenRolesDashboardViewModel *dashboard = [self currentDashboard];
    NSArray<HiddenRolePlayerRecord *> *records = [self.repository allRecords];
    NSString *report = [self.presenter exportReportTextWithDashboard:dashboard records:records];
    [self.logger logEvent:@"Exported Hidden Roles test report."];
    return report;
}

@end
