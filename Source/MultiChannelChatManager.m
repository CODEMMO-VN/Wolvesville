#import "MultiChannelChatManager.h"
#import "Il2CppRuntimeBridge.h"
#import "AdsDiagnosticLogger.h"
#import "ToolkitDebugManager.h"

static NSString *const kMultiChatPrefPrefix = @"AdsControl.MultiChannelChat.Ch";

@interface MultiChannelChatManager ()
@property (nonatomic, strong, readwrite) MultiChannelChatFilterPolicy *policy;
@property (nonatomic, strong, readwrite) MultiChannelChatRepository *repository;
@property (nonatomic, assign, readwrite) BOOL inMatch;
@property (nonatomic, assign, readwrite) NSInteger channelChatJoined;
@property (nonatomic, assign, readwrite) BOOL lastFilterApplied;
@property (nonatomic, copy, readwrite) NSString *diagnosticDetail;
@property (nonatomic, strong, nullable) dispatch_source_t syncTimer;
@property (nonatomic, assign) BOOL isSyncing;
@end

@implementation MultiChannelChatManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _policy = [MultiChannelChatFilterPolicy defaultPolicy];
        _repository = [[MultiChannelChatRepository alloc] init];
        _diagnosticDetail = @"Idle (awaiting match)";
        [self loadPersistedPolicy];
    }
    return self;
}

- (void)dealloc {
    [self stopLiveSync];
}

- (NSString *)defaultsKeyForChannel:(MultiChannelChatChannel)channel {
    return [NSString stringWithFormat:@"%@_%ld", kMultiChatPrefPrefix, (long)channel];
}

- (void)loadPersistedPolicy {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    for (NSNumber *chNum in [MultiChannelChatFilterPolicy supportedChannels]) {
        MultiChannelChatChannel ch = (MultiChannelChatChannel)[chNum integerValue];
        NSString *key = [self defaultsKeyForChannel:ch];
        if ([ud objectForKey:key] != nil) {
            [self.policy setChannel:ch enabled:[ud boolForKey:key]];
        }
    }
}

- (void)savePolicy {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    for (NSNumber *chNum in [MultiChannelChatFilterPolicy supportedChannels]) {
        MultiChannelChatChannel ch = (MultiChannelChatChannel)[chNum integerValue];
        [ud setBool:[self.policy rawToggleStateForChannel:ch] forKey:[self defaultsKeyForChannel:ch]];
    }
    [ud synchronize];
}

- (MultiChannelChatChannel)activeLockedChannel {
    return self.policy.lockedChannel;
}

- (void)setChannel:(MultiChannelChatChannel)channel enabled:(BOOL)enabled {
    if ([self.policy isChannelLocked:channel] && !enabled) {
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT"
                                                message:[NSString stringWithFormat:@"Blocked OFF on locked active channel %@",
                                                         [MultiChannelChatFilterPolicy displayNameForChannel:channel]]];
        if (self.onStateUpdated) {
            self.onStateUpdated();
        }
        return;
    }
    [self.policy setChannel:channel enabled:enabled];
    [self savePolicy];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT"
                                            message:[NSString stringWithFormat:@"Channel %@ = %@",
                                                     [MultiChannelChatFilterPolicy displayNameForChannel:channel],
                                                     enabled ? @"ON" : @"OFF"]];
    [self syncNow];
}

- (void)setAllChannelsEnabled:(BOOL)enabled {
    [self.policy setAllEnabled:enabled];
    [self savePolicy];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT"
                                            message:enabled ? @"All channels = ON" : @"All channels = OFF"];
    [self syncNow];
}

- (void)resetToDefaults {
    [self.policy resetToDefaults];
    [self savePolicy];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT" message:@"Reset channels to default (Village=ON)"];
    [self syncNow];
}

- (void)startLiveSyncIfNeeded {
    if (self.syncTimer) return;
    __weak typeof(self) weakSelf = self;
    dispatch_source_t timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(timer, dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), (uint64_t)(1.0 * NSEC_PER_SEC), (uint64_t)(0.2 * NSEC_PER_SEC));
    dispatch_source_set_event_handler(timer, ^{
        [weakSelf syncNow];
    });
    self.syncTimer = timer;
    dispatch_resume(timer);
}

- (void)stopLiveSync {
    if (self.syncTimer) {
        dispatch_source_cancel(self.syncTimer);
        self.syncTimer = nil;
    }
}

- (void)clearSessionForReason:(NSString *)reason {
    [self stopLiveSync];
    [self.repository resetForMatchId:nil];
    [self.policy updateLockedChannel:0];
    [[Il2CppRuntimeBridge sharedBridge] clearTrackedChatHandles];
    self.inMatch = NO;
    self.channelChatJoined = 0;
    self.lastFilterApplied = NO;
    self.diagnosticDetail = [NSString stringWithFormat:@"Cleared (%@)", reason ?: @"Reset"];
    if (self.onStateUpdated) {
        self.onStateUpdated();
    }
}

- (void)syncNow {
    if (self.isSyncing) return;
    self.isSyncing = YES;

    // 1. Read authoritative channelChatJoined & messages from IL2CPP without applying stale mask first
    // if match state or channelChatJoined changed
    BOOL applyLiveFilter = ![self.policy allChannelsEnabled] || self.lastFilterApplied;
    Il2CppLiveChatSnapshot *snap = [[Il2CppRuntimeBridge sharedBridge]
        captureLiveChatSnapshotWithAllowedChannelMask:[self.policy allowedChannelMask]
                                         applyFilter:applyLiveFilter];

    BOOL wasInMatch = self.inMatch;
    MultiChannelChatChannel prevLocked = self.policy.lockedChannel;
    self.inMatch = snap.inMatch;
    self.channelChatJoined = snap.channelChatJoined;
    self.lastFilterApplied = snap.filterApplied;
    self.diagnosticDetail = snap.diagnosticDetail ?: @"Synced";

    if (snap.inMatch) {
        [self.policy updateLockedChannel:(MultiChannelChatChannel)snap.channelChatJoined];
        if (prevLocked != self.policy.lockedChannel) {
            NSString *lockDesc = [MultiChannelChatFilterPolicy isLockableChannel:self.policy.lockedChannel]
                ? [MultiChannelChatFilterPolicy displayNameForChannel:self.policy.lockedChannel]
                : @"Unlocked (Unknown/None)";
            [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT"
                                                    message:[NSString stringWithFormat:@"Active channel lock -> %@", lockDesc]];
            // Re-apply filter immediately if locked channel changed so newly locked active channel messages show right away
            if (self.lastFilterApplied || ![self.policy allChannelsEnabled]) {
                Il2CppLiveChatSnapshot *resync = [[Il2CppRuntimeBridge sharedBridge]
                    captureLiveChatSnapshotWithAllowedChannelMask:[self.policy allowedChannelMask]
                                                     applyFilter:YES];
                self.lastFilterApplied = resync.filterApplied;
                self.diagnosticDetail = resync.diagnosticDetail ?: self.diagnosticDetail;
                snap = resync;
            }
        }
        [self.repository ingestMessages:snap.messages];
    } else {
        [self.policy updateLockedChannel:0];
        if (wasInMatch) {
            [self.repository resetForMatchId:nil];
        }
    }

    self.isSyncing = NO;
    NSString *chatCode = !snap.il2cppLoaded ? @"WAITING_FOR_RUNTIME" : (!snap.inMatch ? @"LOBBY_IDLE" : (snap.messages.count == 0 ? @"NO_AUTHORIZED_DATA" : (snap.filterApplied ? @"CHAT_FILTER_APPLIED" : @"CHAT_INGESTED")));
    ToolkitDiagnosticSeverity chatSev = !snap.il2cppLoaded ? ToolkitDiagnosticSeverityWarning : ToolkitDiagnosticSeverityInfo;
    if (wasInMatch != snap.inMatch || prevLocked != self.policy.lockedChannel || snap.messages.count > 0 || !snap.il2cppLoaded) {
        [[ToolkitDebugManager sharedManager] setHealthForModule:@"Multi-Channel Chat"
                                                          state:(chatSev == ToolkitDiagnosticSeverityWarning ? @"WARN" : @"OK")
                                                           code:chatCode
                                                         detail:self.diagnosticDetail];
        if (wasInMatch != snap.inMatch || prevLocked != self.policy.lockedChannel) {
            [[ToolkitDebugManager sharedManager] recordModule:@"Multi-Channel Chat"
                                                    component:@"MultiChannelChatManager"
                                                       method:@"syncNow"
                                                     category:@"CHAT"
                                                         code:chatCode
                                                     severity:chatSev
                                                 runtimeState:[[Il2CppRuntimeBridge class] labelForBridgeState:[Il2CppRuntimeBridge sharedBridge].lastBridgeState]
                                                   matchState:snap.inMatch ? @"InMatch" : @"Lobby"
                                                       result:snap.inMatch ? @"SYNCED" : @"IDLE"
                                                 errorDetails:self.diagnosticDetail];
        }
    }
    if (self.onStateUpdated) {
        self.onStateUpdated();
    }
}

- (NSArray<MultiChannelChatMessage *> *)filteredMessages {
    return [self.repository filteredMessagesWithPolicy:self.policy];
}

- (NSString *)channelStatusSummaryForChannel:(MultiChannelChatChannel)channel {
    NSUInteger count = [self.repository messageCountForChannel:channel];
    MultiChannelChatDataStatus st = [self.repository dataStatusForChannel:channel];
    NSString *base = (count == 0 || st == MultiChannelChatDataStatusNoAuthorizedData)
        ? @"NO_AUTHORIZED_DATA"
        : [NSString stringWithFormat:@"%lu msg", (unsigned long)count];
    if ([self.policy isChannelLocked:channel]) {
        return [NSString stringWithFormat:@"LOCKED | %@", base];
    }
    return base;
}

- (NSString *)overallStatusSummary {
    NSString *joined = [MultiChannelChatFilterPolicy displayNameForChannel:(MultiChannelChatChannel)self.channelChatJoined];
    if (!self.inMatch) {
        return [NSString stringWithFormat:@"Filter: %@ | Lobby (Idle)", [self.policy enabledSummary]];
    }
    return [NSString stringWithFormat:@"Filter: %@ | Joined: %@ | %lu/%lu shown",
            [self.policy enabledSummary],
            joined,
            (unsigned long)[self filteredMessages].count,
            (unsigned long)self.repository.totalStoredCount];
}

@end
