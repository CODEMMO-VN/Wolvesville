#import "AnonymousIdentityManager.h"
#import "Il2CppRuntimeBridge.h"
#import "AdsDiagnosticLogger.h"
#import "ToolkitDebugManager.h"

static NSString *const kAnonymousIdentityEnabledKey = @"com.heallios.adscontrol.anonymousIdentity.enabled";

@interface AnonymousIdentityManager ()
@property (nonatomic, assign, readwrite) BOOL enabled;
@property (nonatomic, copy, readwrite) NSArray<AnonymousIdentityEntry *> *recentEntries;
@property (nonatomic, copy, readwrite) NSString *statusDetail;
@property (nonatomic, strong, nullable) dispatch_source_t syncTimer;
@end

@implementation AnonymousIdentityManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _enabled = [[NSUserDefaults standardUserDefaults] boolForKey:kAnonymousIdentityEnabledKey];
        _recentEntries = @[];
        _statusDetail = _enabled ? @"Enabled (awaiting match)" : @"OFF (default chat display)";
        if (_enabled) {
            [self startWatcherIfNeeded];
        }
    }
    return self;
}

- (void)dealloc {
    [self stopWatcherForReason:@"Dealloc"];
}

- (void)startWatcherIfNeeded {
    if (!self.enabled || self.syncTimer) return;
    dispatch_source_t timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(timer,
                              dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)),
                              (uint64_t)(1.5 * NSEC_PER_SEC),
                              (uint64_t)(0.15 * NSEC_PER_SEC));
    __weak typeof(self) weakSelf = self;
    dispatch_source_set_event_handler(timer, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || !strongSelf.enabled) {
            [strongSelf stopWatcherForReason:@"Disabled"];
            return;
        }
        [strongSelf refreshNow];
    });
    self.syncTimer = timer;
    dispatch_resume(timer);
}

- (void)stopWatcherForReason:(NSString *)reason {
    if (self.syncTimer) {
        dispatch_source_cancel(self.syncTimer);
        self.syncTimer = nil;
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"ANON_ID"
                                                message:[NSString stringWithFormat:@"Anonymous identity watcher stopped (%@)", reason ?: @"Stop"]];
    }
}

- (void)setAnonymousIdentityEnabled:(BOOL)enabled {
    self.enabled = enabled;
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:enabled forKey:kAnonymousIdentityEnabledKey];
    [ud synchronize];

    [[AdsDiagnosticLogger sharedLogger] logCategory:@"ANON_ID"
                                            message:enabled ? @"Anonymous Identity = ON" : @"Anonymous Identity = OFF"];
    [[ToolkitDebugManager sharedManager] recordModule:@"ANON_IDENTITY"
                                            component:@"AnonymousIdentityManager"
                                               method:@"setAnonymousIdentityEnabled:"
                                             category:@"ANON_ID"
                                                 code:enabled ? @"ANON_ID_ON" : @"ANON_ID_OFF"
                                             severity:ToolkitDiagnosticSeverityInfo
                                         runtimeState:enabled ? @"ON" : @"OFF"
                                           matchState:nil
                                               result:enabled ? @"ENABLED" : @"DISABLED"
                                         errorDetails:nil];

    if (enabled) {
        [self startWatcherIfNeeded];
        [self refreshNow];
    } else {
        [self stopWatcherForReason:@"User OFF"];
        [[Il2CppRuntimeBridge sharedBridge] restoreAnonymousIdentityMaskIfNeeded];
        self.recentEntries = @[];
        self.statusDetail = @"OFF (default chat display)";
    }
    if (self.onStateUpdated) {
        self.onStateUpdated();
    }
}

- (void)refreshNow {
    if (!self.enabled) return;
    NSString *detail = nil;
    NSArray<AnonymousIdentityEntry *> *entries =
        [[Il2CppRuntimeBridge sharedBridge] inspectAndApplyAnonymousIdentityDisplayWithEnabled:YES
                                                                            diagnosticDetail:&detail];
    self.recentEntries = entries ?: @[];
    self.statusDetail = detail ?: @"No anonymous messages";
    if (self.onStateUpdated) {
        self.onStateUpdated();
    }
}

- (NSString *)summaryStatusText {
    if (!self.enabled) {
        return @"OFF (default chat display)";
    }
    AnonymousIdentityEntry *latest = self.recentEntries.lastObject;
    if (latest) {
        return [latest formattedSummary];
    }
    return self.statusDetail ?: @"Enabled (awaiting messages)";
}

@end
