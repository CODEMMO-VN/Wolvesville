#import "ShowAllPlayerRolesController.h"

@interface ShowAllPlayerRolesController ()
@property (nonatomic, strong, readwrite) PlayerCardRoleRenderer *cardRenderer;
@property (nonatomic, strong, nullable) NSTimer *liveSyncTimer;
@property (atomic, assign) BOOL liveSyncRequested;
@end

@implementation ShowAllPlayerRolesController

+ (instancetype)sharedController {
    static ShowAllPlayerRolesController *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[ShowAllPlayerRolesController alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _cardRenderer = [[PlayerCardRoleRenderer alloc] init];
    }
    return self;
}

+ (int32_t)roleCodeForRoleIdentifier:(nullable NSString *)roleNameOrId {
    return [PlayerCardRoleRenderer roleCodeForRoleIdentifier:roleNameOrId];
}

- (NSUInteger)activeCardIndicatorCount {
    return self.cardRenderer.activeCardCount;
}

- (NSString *)lastSyncSummary {
    return self.cardRenderer.lastRenderSummary;
}

- (void)startLiveSyncWithTickBlock:(void (^)(void))tickBlock {
    if (!tickBlock) return;
    self.liveSyncRequested = YES;
    if (self.liveSyncTimer) return;
    __weak typeof(self) weakSelf = self;
    dispatch_block_t schedule = ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || !strongSelf.liveSyncRequested || strongSelf.liveSyncTimer) return;
        strongSelf.liveSyncTimer = [NSTimer scheduledTimerWithTimeInterval:2.0 repeats:YES block:^(NSTimer * _Nonnull timer) {
            tickBlock();
        }];
    };
    if ([NSThread isMainThread]) {
        schedule();
    } else {
        dispatch_async(dispatch_get_main_queue(), schedule);
    }
}

- (void)stopLiveSync {
    self.liveSyncRequested = NO;
    __weak typeof(self) weakSelf = self;
    dispatch_block_t invalidate = ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        [strongSelf.liveSyncTimer invalidate];
        strongSelf.liveSyncTimer = nil;
    };
    if ([NSThread isMainThread]) {
        invalidate();
    } else {
        dispatch_async(dispatch_get_main_queue(), invalidate);
    }
}

- (void)applyWithEnabled:(BOOL)enabled
                 matchId:(nullable NSString *)matchId
              matchState:(HiddenRoleMatchState)matchState
                 records:(NSArray<HiddenRolePlayerRecord *> *)records {
    if (!enabled) {
        [self clearAllCardIndicators];
        return;
    }
    [self.cardRenderer renderIndicatorsForMatchId:matchId matchState:matchState records:records];
}

- (void)restoreCardIndicatorsOnMatchEnd {
    [self.cardRenderer restoreOriginalCardIndicators];
}

- (void)clearAllCardIndicators {
    [self stopLiveSync];
    [self.cardRenderer restoreOriginalCardIndicators];
}

@end
