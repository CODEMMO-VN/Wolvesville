#import "SpamChatManager.h"
#import "Il2CppRuntimeBridge.h"
#import "AdsDiagnosticLogger.h"

static NSTimeInterval const kSpamChatConfirmPollInterval = 0.25;
static NSTimeInterval const kSpamChatConfirmTimeoutSec = 4.0;

@interface SpamChatManager ()
@property (nonatomic, assign, readwrite) BOOL enabled;
@property (nonatomic, copy, readwrite) NSString *messageContent;
@property (nonatomic, assign, readwrite) NSInteger repeatCount;
@property (nonatomic, assign, readwrite) NSTimeInterval intervalSeconds;
@property (nonatomic, assign, readwrite) NSInteger confirmedCount;
@property (nonatomic, assign, readwrite) NSInteger dispatchedCount;
@property (nonatomic, assign, readwrite) SpamChatStatus status;
@property (nonatomic, assign, readwrite) SpamChatDeliveryStage lastDeliveryStage;
@property (nonatomic, copy, readwrite) NSString *statusReason;
@property (nonatomic, strong, nullable) NSTimer *sendTimer;
@property (nonatomic, strong, nullable) NSTimer *confirmTimer;
@property (nonatomic, assign) uintptr_t lockedControllerPtr;
@property (nonatomic, assign) NSUInteger baselineMatchingCount;
@property (nonatomic, assign) BOOL awaitingServerConfirmation;
@property (nonatomic, assign) NSTimeInterval dispatchTimestamp;
@end

@implementation SpamChatManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _enabled = NO;
        _messageContent = @"";
        _repeatCount = 3;
        _intervalSeconds = 2.0;
        _confirmedCount = 0;
        _dispatchedCount = 0;
        _status = SpamChatStatusIdle;
        _lastDeliveryStage = SpamChatDeliveryStageNone;
        _statusReason = @"Ready";
    }
    return self;
}

- (void)dealloc {
    [self invalidateTimers];
}

- (void)invalidateTimers {
    [self.sendTimer invalidate];
    self.sendTimer = nil;
    [self.confirmTimer invalidate];
    self.confirmTimer = nil;
}

- (void)notifyUpdated {
    if (self.onStateUpdated) {
        self.onStateUpdated();
    }
}

- (void)setMessageContent:(NSString *)messageContent {
    NSString *trimmed = [messageContent stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] ?: @"";
    if (trimmed.length > 250) {
        trimmed = [trimmed substringToIndex:250];
    }
    _messageContent = [trimmed copy];
    [self notifyUpdated];
}

- (void)setRepeatCount:(NSInteger)repeatCount {
    NSInteger clamped = MIN(MAX(repeatCount, kSpamChatMinRepeatCount), kSpamChatMaxRepeatCount);
    _repeatCount = clamped;
    [self notifyUpdated];
}

- (void)setIntervalSeconds:(NSTimeInterval)intervalSeconds {
    NSTimeInterval clamped = MIN(MAX(intervalSeconds, kSpamChatMinIntervalSec), kSpamChatMaxIntervalSec);
    _intervalSeconds = clamped;
    if (self.enabled && self.status == SpamChatStatusRunning && self.sendTimer) {
        [self scheduleSendTimer];
    }
    [self notifyUpdated];
}

- (void)setSpamChatEnabled:(BOOL)enabled {
    if (!enabled) {
        [self stopWithReason:@"Disabled by user"];
        return;
    }
    if (self.enabled && self.status == SpamChatStatusRunning) {
        return;
    }

    NSString *cleanMsg = [self.messageContent stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (cleanMsg.length == 0) {
        self.enabled = NO;
        self.status = SpamChatStatusRejected;
        self.statusReason = @"Message content is empty";
        [self notifyUpdated];
        return;
    }

    SpamChatRuntimeSnapshot *snap = [[Il2CppRuntimeBridge sharedBridge] captureSpamChatSnapshotForMessage:cleanMsg];
    if (!snap.il2cppLoaded || !snap.inMatch || !snap.realtimeConnected || !snap.controllerAlive || snap.localSeatIndex < 0) {
        self.enabled = NO;
        self.status = SpamChatStatusRejected;
        self.statusReason = snap.reason ?: @"Chat runtime unavailable";
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT"
                                                message:[NSString stringWithFormat:@"SpamChat start rejected: %@", self.statusReason]];
        [self notifyUpdated];
        return;
    }

    [self invalidateTimers];
    self.enabled = YES;
    self.confirmedCount = 0;
    self.dispatchedCount = 0;
    self.awaitingServerConfirmation = NO;
    self.lockedControllerPtr = snap.controllerPointer;
    self.baselineMatchingCount = snap.matchingMessageCount;
    self.lastDeliveryStage = SpamChatDeliveryStageClientCreated;
    self.status = SpamChatStatusRunning;
    self.statusReason = [NSString stringWithFormat:@"Running (0/%ld confirmed)", (long)self.repeatCount];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT"
                                            message:[NSString stringWithFormat:@"SpamChat started repeat=%ld interval=%.1fs",
                                                     (long)self.repeatCount, self.intervalSeconds]];
    [self notifyUpdated];

    [self performSingleDispatch];
    if (self.enabled && self.status == SpamChatStatusRunning) {
        [self scheduleSendTimer];
    }
}

- (void)scheduleSendTimer {
    [self.sendTimer invalidate];
    __weak typeof(self) weakSelf = self;
    self.sendTimer = [NSTimer scheduledTimerWithTimeInterval:self.intervalSeconds
                                                     repeats:YES
                                                       block:^(NSTimer * _Nonnull timer) {
        [weakSelf handleSendTimerTick];
    }];
}

- (void)scheduleConfirmTimer {
    [self.confirmTimer invalidate];
    __weak typeof(self) weakSelf = self;
    self.confirmTimer = [NSTimer scheduledTimerWithTimeInterval:kSpamChatConfirmPollInterval
                                                        repeats:YES
                                                          block:^(NSTimer * _Nonnull timer) {
        [weakSelf pollServerConfirmation];
    }];
}

- (void)handleSendTimerTick {
    if (!self.enabled || self.status != SpamChatStatusRunning) {
        [self invalidateTimers];
        return;
    }
    if (self.awaitingServerConfirmation) {
        return;
    }
    if (self.dispatchedCount >= self.repeatCount) {
        return;
    }
    [self performSingleDispatch];
}

- (void)performSingleDispatch {
    if (!self.enabled || self.status != SpamChatStatusRunning) {
        return;
    }
    if ([Il2CppRuntimeBridge isApplicationTerminating]) {
        [self stopWithReason:@"Application terminating"];
        return;
    }

    SpamChatRuntimeSnapshot *snap = [[Il2CppRuntimeBridge sharedBridge] captureSpamChatSnapshotForMessage:self.messageContent];
    if (!snap.inMatch || !snap.realtimeConnected || !snap.controllerAlive ||
        snap.controllerPointer != self.lockedControllerPtr) {
        [self stopWithReason:snap.reason ?: @"Match or chat controller ended"];
        return;
    }

    self.lastDeliveryStage = SpamChatDeliveryStageClientCreated;
    NSString *dispatchErr = nil;
    BOOL dispatched = [[Il2CppRuntimeBridge sharedBridge] dispatchSpamChatMessage:self.messageContent
                                                              expectedControllerPtr:self.lockedControllerPtr
                                                                          reasonOut:&dispatchErr];
    if (!dispatched) {
        [self rejectWithReason:dispatchErr ?: @"Chat dispatch rejected"];
        return;
    }

    self.dispatchedCount += 1;
    self.lastDeliveryStage = SpamChatDeliveryStageDispatched;
    self.awaitingServerConfirmation = YES;
    self.dispatchTimestamp = [NSDate date].timeIntervalSince1970;
    self.statusReason = [NSString stringWithFormat:@"Dispatched %ld/%ld, awaiting server",
                         (long)self.dispatchedCount, (long)self.repeatCount];
    [self scheduleConfirmTimer];
    [self notifyUpdated];
}

- (void)pollServerConfirmation {
    if (!self.enabled || self.status != SpamChatStatusRunning || !self.awaitingServerConfirmation) {
        [self.confirmTimer invalidate];
        self.confirmTimer = nil;
        return;
    }

    SpamChatRuntimeSnapshot *snap = [[Il2CppRuntimeBridge sharedBridge] captureSpamChatSnapshotForMessage:self.messageContent];
    if (!snap.inMatch || !snap.realtimeConnected || !snap.controllerAlive ||
        snap.controllerPointer != self.lockedControllerPtr) {
        [self stopWithReason:snap.reason ?: @"Connection or match lost"];
        return;
    }

    NSUInteger expectedTotal = self.baselineMatchingCount + (NSUInteger)self.confirmedCount + 1U;
    if (snap.matchingMessageCount >= expectedTotal) {
        self.awaitingServerConfirmation = NO;
        [self.confirmTimer invalidate];
        self.confirmTimer = nil;

        self.confirmedCount += 1;
        self.lastDeliveryStage = SpamChatDeliveryStageServerConfirmed;
        if (self.confirmedCount >= self.repeatCount) {
            [self invalidateTimers];
            self.enabled = NO;
            self.status = SpamChatStatusCompleted;
            self.statusReason = [NSString stringWithFormat:@"Completed (%ld/%ld confirmed)",
                                 (long)self.confirmedCount, (long)self.repeatCount];
            [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT" message:self.statusReason];
        } else {
            self.statusReason = [NSString stringWithFormat:@"Confirmed %ld/%ld",
                                 (long)self.confirmedCount, (long)self.repeatCount];
        }
        [self notifyUpdated];
        return;
    }

    NSTimeInterval elapsed = [NSDate date].timeIntervalSince1970 - self.dispatchTimestamp;
    if (elapsed >= kSpamChatConfirmTimeoutSec) {
        [self rejectWithReason:@"Server did not confirm message (rate limit or rejected)"];
    }
}

- (void)rejectWithReason:(NSString *)reason {
    [self invalidateTimers];
    self.enabled = NO;
    self.awaitingServerConfirmation = NO;
    self.status = SpamChatStatusRejected;
    self.statusReason = reason ?: @"Rejected by server";
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT"
                                            message:[NSString stringWithFormat:@"SpamChat rejected: %@", self.statusReason]];
    [self notifyUpdated];
}

- (void)stopWithReason:(NSString *)reason {
    [self invalidateTimers];
    self.enabled = NO;
    self.awaitingServerConfirmation = NO;
    if (self.status == SpamChatStatusRunning || self.status == SpamChatStatusIdle) {
        self.status = SpamChatStatusStopped;
    }
    self.statusReason = reason ?: @"Stopped";
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"CHAT"
                                            message:[NSString stringWithFormat:@"SpamChat stopped: %@", self.statusReason]];
    [self notifyUpdated];
}

- (void)handleEnvironmentInterruptedWithReason:(NSString *)reason {
    if (self.enabled || self.status == SpamChatStatusRunning) {
        [self stopWithReason:reason ?: @"Environment interrupted"];
    }
}

@end
