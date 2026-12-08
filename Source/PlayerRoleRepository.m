#import "PlayerRoleRepository.h"

@interface PlayerRoleRepository ()
@property (nonatomic, copy, readwrite) NSString *activeMatchId;
@property (nonatomic, strong) NSMutableDictionary<NSString *, HiddenRolePlayerRecord *> *recordsByPlayerId;
@property (nonatomic, strong) NSMutableArray<NSString *> *orderedPlayerIds;
@property (nonatomic, strong) dispatch_queue_t syncQueue;
@end

@implementation PlayerRoleRepository

- (instancetype)init {
    self = [super init];
    if (self) {
        _activeMatchId = @"";
        _recordsByPlayerId = [NSMutableDictionary dictionary];
        _orderedPlayerIds = [NSMutableArray array];
        _syncQueue = dispatch_queue_create("com.heallios.hiddenroles.repo", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

- (void)beginMatchSession:(NSString *)matchId {
    NSString *nextId = matchId ?: @"";
    __weak typeof(self) weakSelf = self;
    dispatch_sync(self.syncQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        if (![strongSelf.activeMatchId isEqualToString:nextId]) {
            // Isolate matches: purge previous match records immediately.
            [strongSelf.recordsByPlayerId removeAllObjects];
            [strongSelf.orderedPlayerIds removeAllObjects];
            strongSelf.activeMatchId = nextId;
        }
    });
}

- (void)upsertRecords:(NSArray<HiddenRolePlayerRecord *> *)records {
    __weak typeof(self) weakSelf = self;
    dispatch_sync(self.syncQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        for (HiddenRolePlayerRecord *rec in records) {
            if (rec.playerId.length == 0) continue;
            if (!strongSelf.recordsByPlayerId[rec.playerId]) {
                [strongSelf.orderedPlayerIds addObject:rec.playerId];
            }
            strongSelf.recordsByPlayerId[rec.playerId] = rec;
        }
    });
}

- (void)replaceRecords:(NSArray<HiddenRolePlayerRecord *> *)records forMatchId:(NSString *)matchId {
    NSString *nextId = matchId ?: @"";
    __weak typeof(self) weakSelf = self;
    dispatch_sync(self.syncQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        [strongSelf.recordsByPlayerId removeAllObjects];
        [strongSelf.orderedPlayerIds removeAllObjects];
        strongSelf.activeMatchId = nextId;
        for (HiddenRolePlayerRecord *rec in records) {
            if (rec.playerId.length == 0) continue;
            if (!strongSelf.recordsByPlayerId[rec.playerId]) {
                [strongSelf.orderedPlayerIds addObject:rec.playerId];
            }
            strongSelf.recordsByPlayerId[rec.playerId] = rec;
        }
    });
}

- (NSArray<HiddenRolePlayerRecord *> *)allRecords {
    __block NSArray<HiddenRolePlayerRecord *> *out = @[];
    __weak typeof(self) weakSelf = self;
    dispatch_sync(self.syncQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        NSMutableArray<HiddenRolePlayerRecord *> *list = [NSMutableArray arrayWithCapacity:strongSelf.orderedPlayerIds.count];
        for (NSString *pid in strongSelf.orderedPlayerIds) {
            HiddenRolePlayerRecord *r = strongSelf.recordsByPlayerId[pid];
            if (r) [list addObject:r];
        }
        out = [list copy];
    });
    return out;
}

- (NSArray<HiddenRolePlayerRecord *> *)filteredRecordsWithQuery:(NSString *)query {
    NSArray<HiddenRolePlayerRecord *> *all = [self allRecords];
    NSString *trimmed = [query stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmed.length == 0) return all;

    NSMutableArray<HiddenRolePlayerRecord *> *filtered = [NSMutableArray array];
    for (HiddenRolePlayerRecord *r in all) {
        if ([r.displayName localizedCaseInsensitiveContainsString:trimmed] ||
            [r.roleDisplayName localizedCaseInsensitiveContainsString:trimmed] ||
            [r.faction localizedCaseInsensitiveContainsString:trimmed] ||
            [r.playerId localizedCaseInsensitiveContainsString:trimmed]) {
            [filtered addObject:r];
        }
    }
    return filtered;
}

- (void)clearAll {
    __weak typeof(self) weakSelf = self;
    dispatch_sync(self.syncQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        [strongSelf.recordsByPlayerId removeAllObjects];
        [strongSelf.orderedPlayerIds removeAllObjects];
        strongSelf.activeMatchId = @"";
    });
}

@end
