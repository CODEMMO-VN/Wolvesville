#import <Foundation/Foundation.h>
#import "MultiChannelChatModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface MultiChannelChatRepository : NSObject

@property (nonatomic, copy, nullable, readonly) NSString *activeMatchId;
@property (nonatomic, assign, readonly) NSUInteger totalStoredCount;

- (void)resetForMatchId:(nullable NSString *)matchId;
- (BOOL)ingestMessage:(MultiChannelChatMessage *)message;
- (NSUInteger)ingestMessages:(NSArray<MultiChannelChatMessage *> *)messages;
- (NSArray<MultiChannelChatMessage *> *)allMessages;
- (NSArray<MultiChannelChatMessage *> *)filteredMessagesWithPolicy:(MultiChannelChatFilterPolicy *)policy;
- (NSUInteger)messageCountForChannel:(MultiChannelChatChannel)channel;
- (MultiChannelChatDataStatus)dataStatusForChannel:(MultiChannelChatChannel)channel;

@end

NS_ASSUME_NONNULL_END
