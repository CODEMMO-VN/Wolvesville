#import "F002OutToHomeManager.h"
#import "Il2CppRuntimeBridge.h"
#import "AdsDiagnosticLogger.h"
#import "ToolkitDebugManager.h"
#import <pthread.h>

@interface F002OutToHomeManager ()
@property (nonatomic, assign, readwrite) F002OutToHomeStatus status;
@property (nonatomic, assign, readwrite) F002OutToHomeState flowState;
@property (nonatomic, copy, readwrite) NSString *statusDetail;
@property (nonatomic, copy, readwrite) NSString *backendFleeClassification;
@property (nonatomic, strong, readwrite, nullable) F002MatchSnapshot *lastSnapshot;
@property (nonatomic, assign) BOOL isProcessing;
@property (nonatomic, assign) NSUInteger requestGeneration;
@property (nonatomic, strong, nullable) dispatch_source_t settleObserverTimer;
@property (nonatomic, assign) NSInteger observerTicksRemaining;
@property (nonatomic, assign) BOOL fallbackTriggered;
@end

@implementation F002OutToHomeManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _status = F002OutToHomeStatusEnabled;
        _flowState = F002StateIdle;
        _statusDetail = @"Ready (awaiting match)";
        _backendFleeClassification = @"PENDING_STAGING_BACKEND";
    }
    return self;
}

- (void)dealloc {
    [self stopDisconnectObserverTimer];
}

- (void)stopDisconnectObserverTimer {
    if (self.settleObserverTimer) {
        dispatch_source_cancel(self.settleObserverTimer);
        self.settleObserverTimer = nil;
    }
}

- (void)logEventCode:(NSString *)eventCode
            snapshot:(nullable F002MatchSnapshot *)snap
              detail:(NSString *)detail {
    uint64_t tid = 0;
    pthread_threadid_np(NULL, &tid);
    NSString *matchId = snap ? snap.matchId : @"Unknown";
    NSInteger stage = snap ? snap.gameStage : 0;
    NSString *conn = snap ? [F002OutToHomeModels labelForConnectionState:snap.realtimeConnectionState] : @"Unknown";
    NSString *formatted = [NSString stringWithFormat:@"[%@] match=%@ stage=%ld conn=%@ tid=%llu | %@",
                           eventCode, matchId, (long)stage, conn, (unsigned long long)tid, detail ?: @""];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"F002" message:formatted];
    BOOL isErr = [eventCode isEqualToString:@"OUT_HOME_ERROR"];
    [[ToolkitDebugManager sharedManager] recordModule:@"F002_OUT_TO_HOME"
                                            component:@"F002OutToHomeManager"
                                               method:@"logEventCode:"
                                             category:@"F002"
                                                 code:eventCode
                                             severity:isErr ? ToolkitDiagnosticSeverityError : ToolkitDiagnosticSeverityInfo
                                         runtimeState:[F002OutToHomeModels labelForStatus:self.status]
                                           matchState:[NSString stringWithFormat:@"stage=%ld", (long)stage]
                                               result:formatted
                                         errorDetails:isErr ? detail : nil];
}

- (F002MatchSnapshot *)captureMatchState {
    F002MatchSnapshot *snap = [[Il2CppRuntimeBridge sharedBridge] captureF002MatchStateSnapshot];
    self.lastSnapshot = snap;
    [self logEventCode:@"MATCH_STATE_CAPTURED" snapshot:snap detail:snap.diagnosticDetail];
    return snap;
}

- (void)observeLifecycleEventCode:(NSString *)eventCode detail:(NSString *)detail {
    F002MatchSnapshot *snap = self.lastSnapshot;
    [self logEventCode:eventCode snapshot:snap detail:detail];
}

- (void)cancelActiveFlowForReason:(NSString *)reason {
    self.requestGeneration += 1;
    [self stopDisconnectObserverTimer];
    if (self.isProcessing) {
        self.isProcessing = NO;
        self.flowState = F002StateIdle;
        self.status = F002OutToHomeStatusEnabled;
        self.statusDetail = reason ?: @"Cancelled";
        [self logEventCode:@"OUT_HOME_ERROR" snapshot:self.lastSnapshot detail:(reason ?: @"Flow cancelled")];
        if (self.onStateUpdated) self.onStateUpdated();
    }
}

- (void)startDisconnectLifecycleObserverForGeneration:(NSUInteger)generation {
    [self stopDisconnectObserverTimer];
    self.observerTicksRemaining = 16; // 8.0s total timeout (0.5s ticks)
    self.fallbackTriggered = NO;
    dispatch_source_t timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(timer,
                              dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)),
                              (uint64_t)(0.5 * NSEC_PER_SEC),
                              (uint64_t)(0.1 * NSEC_PER_SEC));
    __weak typeof(self) weakSelf = self;
    dispatch_source_set_event_handler(timer, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || generation != strongSelf.requestGeneration) {
            return;
        }
        strongSelf.observerTicksRemaining -= 1;
        F002MatchSnapshot *cur = [[Il2CppRuntimeBridge sharedBridge] captureF002MatchStateSnapshot];
        strongSelf.lastSnapshot = cur;

        if (cur.realtimeConnectionState == 5) {
            [strongSelf logEventCode:@"CONNECTION_CLOSING" snapshot:cur detail:@"RealtimeConnectionState=DisconnectIntentBegin(5)"];
        } else if (cur.realtimeConnectionState == 6 || cur.isQuitting) {
            if (strongSelf.flowState < F002StateDisconnectConfirmed) {
                strongSelf.flowState = F002StateDisconnectConfirmed;
                strongSelf.statusDetail = @"DISCONNECT_CONFIRMED -> Transitioning Home...";
            }
            [strongSelf logEventCode:@"CONNECTION_CLOSED" snapshot:cur detail:@"RealtimeConnectionState=DisconnectIntentCompleted(6)"];
        } else if (cur.realtimeConnectionState == 3) {
            [strongSelf logEventCode:@"RECONNECT_EVENT" snapshot:cur detail:@"RealtimeConnectionState=Reconnecting(3)"];
        } else if (cur.realtimeConnectionState == 4) {
            [strongSelf logEventCode:@"SESSION_RESTORED" snapshot:cur detail:@"RealtimeConnectionState=Reconnected(4)"];
        }

        // At 4.0s (8 ticks remaining), if still in match, trigger native BackToMenuScene fallback
        if (cur.inMatch && strongSelf.observerTicksRemaining <= 8 && !strongSelf.fallbackTriggered) {
            strongSelf.fallbackTriggered = YES;
            strongSelf.flowState = F002StateTransitioningHome;
            strongSelf.statusDetail = @"TRANSITIONING_HOME (invoking BackToMenuScene fallback)";
            [[Il2CppRuntimeBridge sharedBridge] forceF002BackToMenuSceneFallback];
        }

        if (!cur.inMatch) {
            strongSelf.flowState = F002StateHomeReady;
            strongSelf.status = F002OutToHomeStatusSuccess;
            strongSelf.statusDetail = cur.homeReady ? @"HOME_READY (HomeController active)" : @"HOME_READY (Match exited)";
            strongSelf.isProcessing = NO;
            [strongSelf logEventCode:@"HOME_TRANSITION_COMPLETED"
                            snapshot:cur
                              detail:@"Returned to Home; backend Flee/Rank/Rep requires staging verification"];
            [strongSelf stopDisconnectObserverTimer];
            if (strongSelf.onStateUpdated) {
                strongSelf.onStateUpdated();
            }
            return;
        }

        if (strongSelf.observerTicksRemaining <= 0) {
            strongSelf.flowState = F002StateFailed;
            strongSelf.status = F002OutToHomeStatusFailed;
            strongSelf.statusDetail = @"Timeout waiting for Home transition";
            strongSelf.isProcessing = NO;
            [strongSelf logEventCode:@"OUT_HOME_ERROR"
                            snapshot:cur
                              detail:@"Timeout waiting for match exit / Home transition"];
            [strongSelf stopDisconnectObserverTimer];
            if (strongSelf.onStateUpdated) {
                strongSelf.onStateUpdated();
            }
        }
    });
    self.settleObserverTimer = timer;
    dispatch_resume(timer);
}

- (void)triggerOutToHomeWithCompletion:(nullable void (^)(BOOL dispatched, NSString *detail))completion {
    if (self.isProcessing ||
        self.flowState == F002StateDisconnectRequested ||
        self.flowState == F002StateDisconnectConfirmed ||
        self.flowState == F002StateTransitioningHome) {
        [self logEventCode:@"OUT_HOME_ERROR" snapshot:self.lastSnapshot detail:@"Ignored duplicate click while Processing"];
        if (completion) completion(NO, @"Already processing");
        return;
    }

    self.requestGeneration += 1;
    NSUInteger activeGen = self.requestGeneration;

    F002MatchSnapshot *preSnap = [self captureMatchState];
    if (preSnap.il2cppLoaded && !preSnap.inMatch) {
        self.flowState = F002StateHomeReady;
        self.status = F002OutToHomeStatusEnabled;
        self.statusDetail = preSnap.homeReady ? @"HOME_READY (Already at Home)" : @"Already in Lobby / Not in match";
        if (self.onStateUpdated) self.onStateUpdated();
        if (completion) completion(NO, self.statusDetail);
        return;
    }

    self.isProcessing = YES;
    self.flowState = F002StateDisconnectRequested;
    self.status = F002OutToHomeStatusProcessing;
    self.statusDetail = @"DISCONNECT_REQUESTED: Closing session & transitioning Home...";
    if (self.onStateUpdated) self.onStateUpdated();

    [self logEventCode:@"OUT_HOME_CLICKED" snapshot:preSnap detail:@"User triggered OUT TO HOME (F-002)"];

    F002MatchSnapshot *execSnap = nil;
    NSString *execDetail = nil;
    BOOL dispatched = [[Il2CppRuntimeBridge sharedBridge] executeF002OutToHomeWithoutQuitMessageWithSnapshot:&execSnap
                                                                                          diagnosticDetail:&execDetail];
    if (execSnap) {
        self.lastSnapshot = execSnap;
    }

    if (dispatched) {
        [self logEventCode:@"VOLUNTARY_LEAVE_EVENT_OBSERVED"
                  snapshot:self.lastSnapshot
                    detail:@"ActionReportSuicidal(10) skipped on client"];
        [self logEventCode:@"DISCONNECT_REQUEST_OBSERVED"
                  snapshot:self.lastSnapshot
                    detail:execDetail ?: @"OnEventPlayerWantToQuit(false) + WaitGameConnectionCleanUpAndBackToHome dispatched"];
        self.flowState = F002StateTransitioningHome;
        self.status = F002OutToHomeStatusProcessing;
        self.statusDetail = @"TRANSITIONING_HOME (waiting for Home)...";
        [self startDisconnectLifecycleObserverForGeneration:activeGen];
    } else {
        [self logEventCode:@"OUT_HOME_ERROR"
                  snapshot:self.lastSnapshot
                    detail:execDetail ?: @"Failed to dispatch disconnect"];
        self.flowState = F002StateFailed;
        self.status = F002OutToHomeStatusFailed;
        self.statusDetail = execDetail ?: @"OUT_HOME_ERROR";
        self.isProcessing = NO;
    }

    if (self.onStateUpdated) self.onStateUpdated();
    if (completion) completion(dispatched, self.statusDetail);
}

- (NSString *)summaryStatusText {
    return [NSString stringWithFormat:@"[%@] %@ | Backend: %@",
            [F002OutToHomeModels labelForState:self.flowState],
            self.statusDetail ?: @"Idle",
            self.backendFleeClassification ?: @"PENDING_STAGING_BACKEND"];
}

@end
