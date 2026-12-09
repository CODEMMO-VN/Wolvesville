#import "MiscManager.h"
#import "Il2CppRuntimeBridge.h"
#import "AdsDiagnosticLogger.h"
#import "ToolkitDebugManager.h"

@interface MiscManager ()
@property (nonatomic, strong, readwrite) MiscSettings *settings;
@property (nonatomic, strong, readwrite) MiscThrowItemController *throwItemController;
@property (nonatomic, copy, readwrite) NSString *curtainStatusDetail;
@property (nonatomic, strong, nullable) dispatch_source_t curtainWatchTimer;
@property (nonatomic, copy) NSArray<ThrowItemCatalogEntry *> *cachedAvailableItems;
@end

@implementation MiscManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _settings = [[MiscSettings alloc] init];
        _throwItemController = [[MiscThrowItemController alloc] init];
        _cachedAvailableItems = @[];
        _curtainStatusDetail = _settings.removeFirstNightCurtainEnabled ? @"CURTAIN_ARMED" : @"CURTAIN_OFF";
        [_throwItemController applyEnabled:_settings.spamThrowEnabled
                             targetSeatIdx:_settings.throwTargetSeatIndex
                            selectedItemId:_settings.selectedThrowItemId
                           intervalSeconds:_settings.spamIntervalSeconds];
        if (_settings.removeFirstNightCurtainEnabled) {
            [self startCurtainWatcherIfNeeded];
        }
    }
    return self;
}

- (void)dealloc {
    [self stopCurtainWatcherForReason:@"Dealloc"];
}

- (void)setThrowTargetSeatIndex:(NSInteger)seatIdxTo {
    self.settings.throwTargetSeatIndex = seatIdxTo;
    if (self.throwItemController.enabled) {
        [self.throwItemController applyEnabled:YES
                                 targetSeatIdx:self.settings.throwTargetSeatIndex
                                selectedItemId:self.settings.selectedThrowItemId
                               intervalSeconds:self.settings.spamIntervalSeconds];
    }
}

- (void)setSpamThrowEnabled:(BOOL)enabled {
    self.settings.spamThrowEnabled = enabled;
    if (enabled) {
        [self refreshAvailableThrowItems];
    }
    [self.throwItemController applyEnabled:enabled
                             targetSeatIdx:self.settings.throwTargetSeatIndex
                            selectedItemId:self.settings.selectedThrowItemId
                           intervalSeconds:self.settings.spamIntervalSeconds];
}

- (void)setSelectedThrowItemId:(NSString *)itemId {
    self.settings.selectedThrowItemId = itemId ?: @"";
    [self.throwItemController updateSelectedItemId:self.settings.selectedThrowItemId];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"THROW"
                                            message:[NSString stringWithFormat:@"Selected throw item = %@",
                                                     self.settings.selectedThrowItemId.length > 0 ? self.settings.selectedThrowItemId : @"Auto"]];
}

- (void)setSpamIntervalSeconds:(NSTimeInterval)intervalSeconds {
    self.settings.spamIntervalSeconds = intervalSeconds;
    [self.throwItemController updateIntervalSeconds:self.settings.spamIntervalSeconds];
}

- (void)resetSpamIntervalDefault {
    [self.settings resetSpamIntervalDefault];
    [self.throwItemController updateIntervalSeconds:self.settings.spamIntervalSeconds];
}

- (NSArray<ThrowItemCatalogEntry *> *)refreshAvailableThrowItems {
    NSArray<ThrowItemCatalogEntry *> *items = [[Il2CppRuntimeBridge sharedBridge] fetchAvailableThrowItems];
    self.cachedAvailableItems = items ?: @[];
    return self.cachedAvailableItems;
}

- (NSString *)selectedItemSummaryText {
    NSString *selId = self.settings.selectedThrowItemId;
    if (selId.length == 0) {
        ThrowItemCatalogEntry *first = self.cachedAvailableItems.firstObject;
        return first ? [NSString stringWithFormat:@"Auto: %@", [first displayLabel]] : @"Auto (Game Selected / Owned)";
    }
    for (ThrowItemCatalogEntry *entry in self.cachedAvailableItems) {
        if ([entry.itemId isEqualToString:selId]) {
            return [entry displayLabel];
        }
    }
    return [NSString stringWithFormat:@"%@ (Unverified/Re-select)", selId];
}

- (void)startCurtainWatcherIfNeeded {
    if (!self.settings.removeFirstNightCurtainEnabled || self.curtainWatchTimer) return;
    dispatch_source_t timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(timer,
                              dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)),
                              (uint64_t)(1.0 * NSEC_PER_SEC),
                              (uint64_t)(0.1 * NSEC_PER_SEC));
    __weak typeof(self) weakSelf = self;
    dispatch_source_set_event_handler(timer, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || !strongSelf.settings.removeFirstNightCurtainEnabled) {
            [strongSelf stopCurtainWatcherForReason:@"Disabled"];
            return;
        }
        [strongSelf applyFirstNightCurtainRemovalIfNeeded];
    });
    self.curtainWatchTimer = timer;
    dispatch_resume(timer);
}

- (void)stopCurtainWatcherForReason:(NSString *)reason {
    if (self.curtainWatchTimer) {
        dispatch_source_cancel(self.curtainWatchTimer);
        self.curtainWatchTimer = nil;
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"CURTAIN"
                                                message:[NSString stringWithFormat:@"Curtain watcher stopped (%@)", reason ?: @"Stop"]];
    }
}

- (void)setRemoveFirstNightCurtainEnabled:(BOOL)enabled {
    self.settings.removeFirstNightCurtainEnabled = enabled;
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"CURTAIN"
                                            message:enabled ? @"Remove First-Night Curtain = ON" : @"Remove First-Night Curtain = OFF"];
    [[ToolkitDebugManager sharedManager] recordModule:@"F001_CURTAIN"
                                            component:@"MiscManager"
                                               method:@"setRemoveFirstNightCurtainEnabled:"
                                             category:@"CURTAIN"
                                                 code:enabled ? @"CURTAIN_ON" : @"CURTAIN_OFF"
                                             severity:ToolkitDiagnosticSeverityInfo
                                         runtimeState:enabled ? @"ON" : @"OFF"
                                           matchState:nil
                                               result:enabled ? @"ENABLED" : @"DISABLED"
                                         errorDetails:nil];
    if (enabled) {
        [self startCurtainWatcherIfNeeded];
        [self applyFirstNightCurtainRemovalIfNeeded];
    } else {
        [self stopCurtainWatcherForReason:@"User OFF"];
        self.curtainStatusDetail = @"CURTAIN_OFF";
    }
}

- (BOOL)applyFirstNightCurtainRemovalIfNeeded {
    BOOL enabled = self.settings.removeFirstNightCurtainEnabled;
    if (!enabled) {
        self.curtainStatusDetail = @"CURTAIN_OFF";
        return NO;
    }
    [self startCurtainWatcherIfNeeded];
    NSUInteger hiddenCount = 0;
    NSString *detail = nil;
    BOOL applied = [[Il2CppRuntimeBridge sharedBridge] applyFirstNightCurtainRemovalWithEnabled:YES
                                                                                     updatedCount:&hiddenCount
                                                                                 diagnosticDetail:&detail];
    self.curtainStatusDetail = detail ?: @"CURTAIN_UNKNOWN";
    if (applied && hiddenCount > 0) {
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"CURTAIN" message:self.curtainStatusDetail];
        [[ToolkitDebugManager sharedManager] recordModule:@"F001_CURTAIN"
                                                component:@"Il2CppRuntimeBridge"
                                                   method:@"HideCurtainFirstNight"
                                                 category:@"CURTAIN"
                                                     code:@"CURTAIN_APPLIED"
                                                 severity:ToolkitDiagnosticSeverityInfo
                                             runtimeState:@"APPLIED"
                                               matchState:@"Night(3)"
                                                   result:self.curtainStatusDetail
                                             errorDetails:nil];
    }
    return applied;
}

- (ThrowItemDiagnosticCode)runThrowDiagnosticAndExecute:(BOOL)execute {
    return [self.throwItemController runDiagnosticWithTargetSeat:self.settings.throwTargetSeatIndex
                                          executeAuthorizedThrow:execute];
}

- (void)stopActiveTestsForReason:(NSString *)reason {
    self.settings.spamThrowEnabled = NO;
    [self.throwItemController stopForReason:reason];
    [self stopCurtainWatcherForReason:reason];
}

- (NSString *)summaryStatusText {
    return [NSString stringWithFormat:@"[%@] %@ | %@",
            [MiscModels labelForDiagnosticCode:self.throwItemController.lastDiagnosticCode],
            [MiscModels labelForSendStage:self.throwItemController.lastSendStage],
            self.throwItemController.detail ?: @"Idle"];
}

@end
