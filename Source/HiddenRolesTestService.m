#import "HiddenRolesTestService.h"
#import "AdsDiagnosticLogger.h"
#import <Network/Network.h>

@interface HiddenRolesTestService ()
@property (nonatomic, assign, readwrite) HiddenRolesSourceState sourceState;
@property (nonatomic, assign, readwrite) BOOL isRefreshing;
@property (nonatomic, copy, readwrite) NSString *sessionStatus;
@property (nonatomic, copy, readwrite) NSString *dataSourceStatus;
@property (nonatomic, copy, readwrite) NSString *playerListSummary;
@property (nonatomic, copy, readwrite) NSString *roleInfoSummary;
@end

@implementation HiddenRolesTestService

- (instancetype)init {
    self = [super init];
    if (self) {
        _sourceState = HiddenRolesSourceUnknown;
        _isRefreshing = NO;
        _sessionStatus = @"Inactive (No test feed)";
        _dataSourceStatus = @"Unknown";
        _playerListSummary = @"Players: Unknown (No authorized test feed)";
        _roleInfoSummary = @"Roles: Unknown";
    }
    return self;
}

- (void)refreshWithCompletion:(void (^)(void))completion {
    if (self.isRefreshing) return;
    self.isRefreshing = YES;
    self.sourceState = HiddenRolesSourceChecking;
    self.sessionStatus = @"Checking authorized test source...";
    self.dataSourceStatus = @"Checking";
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"TEST" message:@"Refreshing Hidden Roles test feed"];

    if (@available(iOS 12.0, *)) {
        nw_path_monitor_t monitor = nw_path_monitor_create();
        nw_path_monitor_set_queue(monitor, dispatch_get_main_queue());
        __weak typeof(self) weakSelf = self;
        __block BOOL handled = NO;

        void (^finish)(HiddenRolesSourceState, NSString *, NSString *) = ^(HiddenRolesSourceState st, NSString *sess, NSString *src) {
            if (handled) return;
            handled = YES;
            nw_path_monitor_cancel(monitor);
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf) return;
            strongSelf.isRefreshing = NO;
            strongSelf.sourceState = st;
            strongSelf.sessionStatus = sess;
            strongSelf.dataSourceStatus = src;
            strongSelf.playerListSummary = @"Players: Unknown (Requires authorized test feed)";
            strongSelf.roleInfoSummary = @"Roles: Unknown (Never guessed or spoofed)";
            [[AdsDiagnosticLogger sharedLogger] logCategory:@"TEST" message:src];
            if (completion) completion();
        };

        nw_path_monitor_set_update_handler(monitor, ^(nw_path_t _Nonnull path) {
            if (nw_path_get_status(path) != nw_path_status_satisfied) {
                finish(HiddenRolesSourceUnavailable, @"Inactive (Offline)", @"Unavailable: Offline");
            } else {
                finish(HiddenRolesSourceUnavailable, @"Inactive (No test feed)", @"Unavailable: No authorized Wolvesville test API");
            }
        });
        nw_path_monitor_start(monitor);

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(4.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            finish(HiddenRolesSourceUnavailable, @"Inactive (Timeout)", @"Unavailable: Timed out");
        });
    } else {
        self.isRefreshing = NO;
        self.sourceState = HiddenRolesSourceUnavailable;
        self.sessionStatus = @"Inactive (iOS 12+ required)";
        self.dataSourceStatus = @"Unavailable";
        self.playerListSummary = @"Players: Unknown";
        self.roleInfoSummary = @"Roles: Unknown";
        if (completion) completion();
    }
}

@end
