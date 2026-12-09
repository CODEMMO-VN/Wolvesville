#import "MiscThrowItemController.h"
#import "AdsDiagnosticLogger.h"
#import "Il2CppRuntimeBridge.h"
#import "ToolkitDebugManager.h"

@interface MiscThrowItemController ()
@property (nonatomic, assign, readwrite) BOOL enabled;
@property (nonatomic, assign, readwrite) MiscFeatureStatus status;
@property (nonatomic, assign, readwrite) ThrowItemDiagnosticCode lastDiagnosticCode;
@property (nonatomic, assign, readwrite) ThrowItemSendStage lastSendStage;
@property (nonatomic, copy, readwrite) NSString *detail;
@property (nonatomic, copy, readwrite) NSString *activeItemId;
@property (nonatomic, assign, readwrite) NSTimeInterval intervalSeconds;
@property (nonatomic, strong, nullable) NSDate *lastDispatchDate;
@property (nonatomic, strong, nullable) NSTimer *autoThrowTimer;
@property (nonatomic, assign) NSInteger activeTargetSeatIdx;
@end

@implementation MiscThrowItemController

- (instancetype)init {
    self = [super init];
    if (self) {
        _enabled = NO;
        _status = MiscFeatureStatusDisabled;
        _lastDiagnosticCode = ThrowItemDiagModuleDisabled;
        _lastSendStage = ThrowItemStageIdle;
        _detail = @"MODULE_DISABLED: Spam Throw Item is OFF";
        _activeItemId = @"";
        _intervalSeconds = 1.5;
    }
    return self;
}

- (void)dealloc {
    [self stopAutoThrowTimer];
}

- (void)stopAutoThrowTimer {
    if (self.autoThrowTimer) {
        [self.autoThrowTimer invalidate];
        self.autoThrowTimer = nil;
    }
}

- (void)startAutoThrowTimerIfNeeded {
    if (!self.enabled || self.autoThrowTimer) return;
    NSTimeInterval interval = MIN(MAX(self.intervalSeconds, 0.5), 5.0);
    __weak typeof(self) weakSelf = self;
    dispatch_block_t schedule = ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || !strongSelf.enabled || strongSelf.autoThrowTimer) return;
        strongSelf.autoThrowTimer = [NSTimer scheduledTimerWithTimeInterval:interval repeats:YES block:^(NSTimer * _Nonnull timer) {
            __strong typeof(weakSelf) innerSelf = weakSelf;
            if (!innerSelf || !innerSelf.enabled) {
                [timer invalidate];
                return;
            }
            ThrowItemDiagnosticCode code = [innerSelf runDiagnosticWithTargetSeat:innerSelf.activeTargetSeatIdx
                                                           executeAuthorizedThrow:YES];
            if (code == ThrowItemDiagInvalidMatchState) {
                [innerSelf stopForReason:@"Match Inactive"];
            }
            if (innerSelf.onStateUpdated) {
                innerSelf.onStateUpdated();
            }
        }];
    };
    if ([NSThread isMainThread]) {
        schedule();
    } else {
        dispatch_async(dispatch_get_main_queue(), schedule);
    }
}

- (void)applyEnabled:(BOOL)enabled targetSeatIdx:(NSInteger)seatIdxTo {
    [self applyEnabled:enabled
         targetSeatIdx:seatIdxTo
        selectedItemId:self.activeItemId
       intervalSeconds:self.intervalSeconds];
}

- (void)applyEnabled:(BOOL)enabled
       targetSeatIdx:(NSInteger)seatIdxTo
      selectedItemId:(nullable NSString *)itemId
     intervalSeconds:(NSTimeInterval)intervalSeconds {
    self.enabled = enabled;
    self.activeTargetSeatIdx = seatIdxTo;
    self.activeItemId = itemId ?: @"";
    self.intervalSeconds = MIN(MAX(intervalSeconds, 0.5), 5.0);
    if (!enabled) {
        [self stopAutoThrowTimer];
        self.status = MiscFeatureStatusDisabled;
        self.lastDiagnosticCode = ThrowItemDiagModuleDisabled;
        self.lastSendStage = ThrowItemStageIdle;
        self.detail = @"MODULE_DISABLED: Disabled (Stopped)";
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"THROW" message:@"Spam Throw Item = OFF"];
        [[ToolkitDebugManager sharedManager] recordModule:@"Spam Throw Item"
                                                component:@"MiscThrowItemController"
                                                   method:@"applyEnabled:targetSeatIdx:"
                                                 category:@"THROW"
                                                     code:@"MODULE_OFF"
                                                 severity:ToolkitDiagnosticSeverityInfo
                                             runtimeState:@"IDLE"
                                               matchState:nil
                                                   result:@"DISABLED"
                                             errorDetails:nil];
        return;
    }
    [self stopAutoThrowTimer];
    [self runDiagnosticWithTargetSeat:seatIdxTo executeAuthorizedThrow:NO];
    [self startAutoThrowTimerIfNeeded];
}

- (void)updateIntervalSeconds:(NSTimeInterval)intervalSeconds {
    NSTimeInterval clamped = MIN(MAX(intervalSeconds, 0.5), 5.0);
    if (fabs(self.intervalSeconds - clamped) < 0.01) return;
    self.intervalSeconds = clamped;
    if (self.enabled) {
        [self stopAutoThrowTimer];
        [self startAutoThrowTimerIfNeeded];
    }
}

- (void)updateSelectedItemId:(nullable NSString *)itemId {
    self.activeItemId = itemId ?: @"";
    if (self.enabled) {
        [self runDiagnosticWithTargetSeat:self.activeTargetSeatIdx executeAuthorizedThrow:NO];
    }
}

- (void)stopForReason:(NSString *)reason {
    [self stopAutoThrowTimer];
    if (self.enabled) {
        self.enabled = NO;
        self.status = MiscFeatureStatusDisabled;
        self.lastDiagnosticCode = ThrowItemDiagModuleDisabled;
        self.detail = [NSString stringWithFormat:@"MODULE_DISABLED: Stopped (%@)", reason ?: @"Reset"];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"THROW" message:[NSString stringWithFormat:@"Stopped Spam Throw Item: %@", reason ?: @"Reset"]];
    }
}

- (ThrowItemDiagnosticCode)runDiagnosticWithTargetSeat:(NSInteger)seatIdxTo executeAuthorizedThrow:(BOOL)execute {
    if (!self.enabled) {
        self.status = MiscFeatureStatusDisabled;
        self.lastDiagnosticCode = ThrowItemDiagModuleDisabled;
        self.detail = @"MODULE_DISABLED: Spam Throw Item is OFF";
        return self.lastDiagnosticCode;
    }

    NSTimeInterval minCooldown = MAX(0.4, self.intervalSeconds * 0.8);
    if (execute && self.lastDispatchDate && [[NSDate date] timeIntervalSinceDate:self.lastDispatchDate] < minCooldown) {
        self.status = MiscFeatureStatusError;
        self.lastDiagnosticCode = ThrowItemDiagActionRejected;
        self.lastSendStage = ThrowItemStageRejected;
        self.detail = [NSString stringWithFormat:@"ACTION_REJECTED: Client cooldown (>= %.1fs) enforced", minCooldown];
        return self.lastDiagnosticCode;
    }

    [[AdsDiagnosticLogger sharedLogger] logCategory:@"THROW"
                                            message:[NSString stringWithFormat:@"Step 1-2: Module=ON | TargetSeat=%ld | Item=%@ | Interval=%.1fs | Mode=%@",
                                                     (long)seatIdxTo,
                                                     self.activeItemId.length > 0 ? self.activeItemId : @"Auto",
                                                     self.intervalSeconds,
                                                     execute ? @"Execute(1x)" : @"ValidateOnly"]];

    Il2CppThrowItemDiagnosticSnapshot *snap = [[Il2CppRuntimeBridge sharedBridge] inspectOrExecuteThrowItemWithEnabled:self.enabled
                                                                                                         targetSeatIndex:seatIdxTo
                                                                                                          selectedItemId:self.activeItemId
                                                                                            executeSingleAuthorizedThrow:execute];
    self.lastDiagnosticCode = snap.diagnosticCode;
    self.lastSendStage = snap.sendStage;
    self.detail = snap.diagnosticDetail ?: [MiscModels labelForDiagnosticCode:snap.diagnosticCode];

    [[AdsDiagnosticLogger sharedLogger] logCategory:@"THROW"
                                            message:[NSString stringWithFormat:@"Step 3-7: Runtime=%@ | InMatch=%@ | LocalSeat=%ld | Item=%@ (qty=%ld)",
                                                     snap.il2cppLoaded ? @"READY" : @"NOT_READY",
                                                     snap.inMatch ? @"YES" : @"NO",
                                                     (long)snap.localSeatIndex,
                                                     snap.selectedItemId ?: @"None",
                                                     (long)snap.ownedQuantity]];

    if (snap.diagnosticCode == ThrowItemDiagActionSucceeded) {
        if (execute && snap.actionInvoked) {
            self.lastDispatchDate = [NSDate date];
            [[AdsDiagnosticLogger sharedLogger] logCategory:@"THROW"
                                                    message:@"Step 8-10: ClientDispatch=SENT | ServerResponse=AWAITING_RESPONSE_THROW_STUFF"];
        }
        self.status = MiscFeatureStatusEnabled;
    } else if (snap.diagnosticCode == ThrowItemDiagIl2CppNotReady ||
               snap.diagnosticCode == ThrowItemDiagInvalidMatchState ||
               snap.diagnosticCode == ThrowItemDiagItemNotAvailable) {
        self.status = MiscFeatureStatusUnavailable;
    } else {
        self.status = MiscFeatureStatusError;
    }
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"THROW"
                                            message:[NSString stringWithFormat:@"Step 11 (UI): [%@] %@",
                                                     [MiscModels labelForDiagnosticCode:self.lastDiagnosticCode],
                                                     self.detail]];
    NSString *tkCode = @"VALIDATION_READY";
    ToolkitDiagnosticSeverity tkSev = ToolkitDiagnosticSeverityInfo;
    if (snap.diagnosticCode == ThrowItemDiagIl2CppNotReady) { tkCode = @"WAITING_FOR_RUNTIME"; tkSev = ToolkitDiagnosticSeverityWarning; }
    else if (snap.diagnosticCode == ThrowItemDiagInvalidMatchState) { tkCode = @"WAITING_FOR_MATCH"; tkSev = ToolkitDiagnosticSeverityWarning; }
    else if (snap.diagnosticCode == ThrowItemDiagInvalidTarget) { tkCode = @"INVALID_TARGET"; tkSev = ToolkitDiagnosticSeverityError; }
    else if (snap.diagnosticCode == ThrowItemDiagItemNotAvailable) { tkCode = @"INVALID_ITEM"; tkSev = ToolkitDiagnosticSeverityWarning; }
    else if (snap.diagnosticCode == ThrowItemDiagActionRejected) { tkCode = @"VALIDATION_REJECTED"; tkSev = ToolkitDiagnosticSeverityError; }
    else if (snap.diagnosticCode == ThrowItemDiagActionSucceeded) { tkCode = (execute && snap.actionInvoked) ? @"CLIENT_DISPATCHED" : @"VALIDATION_READY"; }
    else if (snap.diagnosticCode != ThrowItemDiagModuleDisabled) { tkCode = @"EXECUTION_FAILED"; tkSev = ToolkitDiagnosticSeverityError; }

    [[ToolkitDebugManager sharedManager] recordModule:@"Spam Throw Item"
                                            component:@"MiscThrowItemController"
                                               method:@"runDiagnosticWithTargetSeat:executeAuthorizedThrow:"
                                             category:@"THROW"
                                                 code:tkCode
                                             severity:tkSev
                                         runtimeState:snap.il2cppLoaded ? @"RUNTIME_READY" : @"WAITING_FOR_IL2CPP"
                                           matchState:snap.inMatch ? @"InMatch" : @"Lobby"
                                               result:[MiscModels labelForDiagnosticCode:self.lastDiagnosticCode]
                                         errorDetails:(tkSev == ToolkitDiagnosticSeverityError ? self.detail : nil)];
    return self.lastDiagnosticCode;
}

- (MiscFeatureStatus)evaluateThrowSequenceWithOwned:(BOOL)owned
                                           quantity:(NSInteger)quantity
                                    cooldownSeconds:(NSTimeInterval)cooldown
                                      targetSeatIdx:(NSInteger)seatIdxTo
                                        matchActive:(BOOL)matchActive
                                      networkOnline:(BOOL)online
                                     requestedCount:(NSInteger)count {
    if (!self.enabled) {
        self.status = MiscFeatureStatusDisabled;
        self.lastDiagnosticCode = ThrowItemDiagModuleDisabled;
        self.detail = @"MODULE_DISABLED";
        return self.status;
    }
    if (!online) {
        [self stopForReason:@"Network Offline"];
        self.status = MiscFeatureStatusError;
        self.lastDiagnosticCode = ThrowItemDiagActionRejected;
        return self.status;
    }
    if (!matchActive) {
        [self stopForReason:@"Match Inactive"];
        self.lastDiagnosticCode = ThrowItemDiagInvalidMatchState;
        return self.status;
    }
    if (!owned || quantity <= 0) {
        self.status = MiscFeatureStatusError;
        self.lastDiagnosticCode = ThrowItemDiagItemNotAvailable;
        self.detail = @"ITEM_NOT_AVAILABLE: Zero inventory or not owned";
        return self.status;
    }
    if (seatIdxTo < 1 || seatIdxTo > 16) {
        self.status = MiscFeatureStatusError;
        self.lastDiagnosticCode = ThrowItemDiagInvalidTarget;
        self.detail = @"INVALID_TARGET: seatIdxTo out of range 1..16";
        return self.status;
    }
    if (cooldown < 1.0) {
        self.status = MiscFeatureStatusError;
        self.lastDiagnosticCode = ThrowItemDiagActionRejected;
        self.detail = @"ACTION_REJECTED: Cooldown >= 1.0s enforced";
        return self.status;
    }
    if (count <= 0 || count > 5) {
        self.status = MiscFeatureStatusError;
        self.lastDiagnosticCode = ThrowItemDiagActionRejected;
        self.detail = @"ACTION_REJECTED: Bounded max burst = 5";
        return self.status;
    }
    self.status = MiscFeatureStatusEnabled;
    self.lastDiagnosticCode = ThrowItemDiagActionSucceeded;
    self.detail = [NSString stringWithFormat:@"READY: seatIdxTo=%ld, count=%ld", (long)seatIdxTo, (long)count];
    return self.status;
}

@end
