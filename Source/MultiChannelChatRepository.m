#import "MultiChannelChatRepository.h"

@interface MultiChannelChatRepository ()
@property (nonatomic, copy, nullable, readwrite) NSString *activeMatchId;
@property (nonatomic, strong) NSMutableArray<MultiChannelChatMessage *> *orderedMessages;
@property (nonatomic, strong) NSMutableSet<NSString *> *seenKeys;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, NSNumber *> *channelCounts;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, NSNumber *> *channelStatuses;
@end

@implementation MultiChannelChatRepository

- (instancetype)init {
    self = [super init];
    if (self) {
        _orderedMessages = [NSMutableArray array];
        _seenKeys = [NSMutableSet set];
        _channelCounts = [NSMutableDictionary dictionary];
        _channelStatuses = [NSMutableDictionary dictionary];
    }
    return self;
}

- (NSUInteger)totalStoredCount {
    return self.orderedMessages.count;
}

- (void)resetForMatchId:(nullable NSString *)matchId {
    self.activeMatchId = matchId;
    [self.orderedMessages removeAllObjects];
    [self.seenKeys removeAllObjects];
    [self.channelCounts removeAllObjects];
    [self.channelStatuses removeAllObjects];
}

- (BOOL)ingestMessage:(MultiChannelChatMessage *)message {
    if (!message || !message.isAuthorizedSource) {
        return NO;
    }
    BOOL isSystemNotice = (message.channel == 0 || message.channel == MultiChannelChatChannelNone) &&
                          (message.logChatType >= 3 && message.logChatType <= 9);
    if (!isSystemNotice && (message.channel < MultiChannelChatChannelNone || message.channel > MultiChannelChatChannelPwf)) {
        return NO;
    }
    if ([self.seenKeys containsObject:message.messageKey]) {
        return NO;
    }

    [self.seenKeys addObject:message.messageKey];

    // Insert preserving chronological timestamp order (stable on ties)
    NSUInteger insertIdx = self.orderedMessages.count;
    if (message.timestamp > 0 && self.orderedMessages.count > 0) {
        while (insertIdx > 0) {
            MultiChannelChatMessage *prev = self.orderedMessages[insertIdx - 1];
            if (prev.timestamp <= message.timestamp) {
                break;
            }
            insertIdx--;
        }
    }
    [self.orderedMessages insertObject:message atIndex:insertIdx];

    NSNumber *chKey = @(message.channel);
    NSUInteger prevCount = [self.channelCounts[chKey] unsignedIntegerValue];
    self.channelCounts[chKey] = @(prevCount + 1);

    MultiChannelChatDataStatus prevStatus = (MultiChannelChatDataStatus)[self.channelStatuses[chKey] integerValue];
    if (message.dataStatus == MultiChannelChatDataStatusAuthorizedLiveData ||
        prevStatus == MultiChannelChatDataStatusNoAuthorizedData) {
        self.channelStatuses[chKey] = @(message.dataStatus);
    }

    return YES;
}

- (NSUInteger)ingestMessages:(NSArray<MultiChannelChatMessage *> *)messages {
    NSUInteger added = 0;
    for (MultiChannelChatMessage *msg in messages) {
        if ([self ingestMessage:msg]) {
            added++;
        }
    }
    return added;
}

- (NSArray<MultiChannelChatMessage *> *)allMessages {
    return [self.orderedMessages copy];
}

- (NSArray<MultiChannelChatMessage *> *)filteredMessagesWithPolicy:(MultiChannelChatFilterPolicy *)policy {
    if (!policy) {
        return @[];
    }
    NSMutableArray<MultiChannelChatMessage *> *result = [NSMutableArray arrayWithCapacity:self.orderedMessages.count];
    for (MultiChannelChatMessage *msg in self.orderedMessages) {
        if ([policy shouldDisplayMessage:msg]) {
            [result addObject:msg];
        }
    }
    return result;
}

- (NSUInteger)messageCountForChannel:(MultiChannelChatChannel)channel {
    return [self.channelCounts[@(channel)] unsignedIntegerValue];
}

- (MultiChannelChatDataStatus)dataStatusForChannel:(MultiChannelChatChannel)channel {
    NSNumber *val = self.channelStatuses[@(channel)];
    if (!val) {
        return MultiChannelChatDataStatusNoAuthorizedData;
    }
    return (MultiChannelChatDataStatus)[val integerValue];
}

@end
